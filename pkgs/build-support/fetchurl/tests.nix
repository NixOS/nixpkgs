{
  lib,
  testers,
  fetchurl,
  writeShellScriptBin,
  writeText,
  jq,
  moreutils,
  emptyFile,
  hello,
  ...
}:
let
  testFlagAppending =
    args:
    testers.invalidateFetcherByDrvHash
      (fetchurl.override (previousArgs: {
        curl = (
          writeShellScriptBin "curl" ''
            set -eu -o pipefail
            hasFoo=
            hasBar=
            echo "curl-mock-expecting-flags: get flags: $*" >&2
            for arg; do
              case "$arg" in
              -V|--version)
                ${lib.getExe previousArgs.curl} "$arg"
                exit "$?"
                ;;
              --foo)
                echo "curl-mock-expecting-flags: \`--foo' found in the argument list passed to \`curl'." >&2
                hasFoo=1
                ;;
              --bar)
                echo "curl-mock-expecting-flags: \`--bar' found in the argument list passed to \`curl'." >&2
                hasBar=1
                ;;
              esac
            done
            if [[ -z "$hasFoo" ]]; then
              echo "ERROR: curl-mock-expecting-flags: \`--foo' missing in the argument list passed to \`curl'." >&2
            fi
            if [[ -z "$hasBar" ]]; then
              echo "ERROR: curl-mock-expecting-flags: \`--bar' missing in the argument list passed to \`curl'." >&2
            fi
            if [[ -n "$hasFoo" ]] && [[ -n "$hasBar" ]]; then
              touch $out
            else
              exit 1
            fi
          ''
        );
      }))
      (
        {
          url = "https://www.example.com/source";
          hash = emptyFile.outputHash;
          recursiveHash = true; # aligned with emptyFile
        }
        // args
      );
  # fetchurl whose curl runs `answer` for each download, which goes to
  # $out, with the call number in `call`. The hashed-mirror probe (--head)
  # gets a 404.
  fetchurlWithMockCurl =
    answer:
    fetchurl.override (previousArgs: {
      curl = writeShellScriptBin "curl" ''
        set -eu -o pipefail
        for arg; do
          case "$arg" in
          -V|--version)
            exec ${lib.getExe previousArgs.curl} "$arg"
            ;;
          --head)
            printf 404
            exit 22
            ;;
          esac
        done
        echo >> "$NIX_BUILD_TOP/curl-calls"
        call=$(wc -l < "$NIX_BUILD_TOP/curl-calls")
        echo "curl-mock: call $call: $*" >&2
        ${answer}
      '';
    });

  # A fetch from `urls` whose curl runs `answer` and that must fail after
  # `calls` calls, with each of `log` in the build log.
  # Not fixed-output: testBuildFailure records the failure as the output.
  testGivesUp =
    {
      name,
      answer,
      urls ? [ "https://www.example.com/source" ],
      calls ? 1,
      log ? [ ],
    }:
    testers.testBuildFailure' {
      drv =
        (
          (fetchurlWithMockCurl ''
            # Stop a builder that would retry forever with an HTTP error,
            # which it never resumes after.
            if ((call > 10)); then
              exit 22
            fi
            ${answer}
          '')
            {
              name = "test-fetchurl-${name}";
              inherit urls;
              hash = emptyFile.outputHash;
              recursiveHash = true;
            }
        ).overrideAttrs
          {
            outputHash = null;
            outputHashAlgo = null;
            outputHashMode = null;
          };
      expectedBuilderLogEntries = [
        "curl-mock: call ${toString calls}:"
        "error: cannot download"
      ]
      ++ log;
      script = ''
        if grep -q "curl-mock: call ${toString (calls + 1)}:" "$failed/testBuildFailure.log"; then
          nixErrorLog "retried a download that cannot succeed"
          exit 1
        fi
      '';
    };
in
{
  # Tests that we can add curl flags via curlOpts (space separated)
  flag-appending-curlOpts = testFlagAppending {
    name = "test-fetchurl-flag-appending-curlOpts";
    curlOpts = "--foo --bar";
  };

  # Tests that we can add curl flags via curlOptsList
  flag-appending-curlOptsList = testFlagAppending {
    name = "test-fetchurl-flag-appending-curlOptsList";
    curlOptsList = [
      "--foo"
      "--bar"
    ];
  };

  # Tests that we can add curl flags via NIX_CURL_FLAGS (space separated)
  flag-appending-curlOptsEnv = testFlagAppending {
    name = "test-fetchurl-flag-appending-env";
    derivationArgs.env.NIX_CURL_FLAGS = "--foo --bar";
  };

  # Tests that we can use the netrcPhase and add curl flags
  flag-appending-netrcPhase-curlOpts = testFlagAppending {
    name = "test-fetchurl-flag-appending-netrcPhase-curlOpts";
    netrcPhase = ''
      touch netrc
      curlOpts="$curlOpts --foo --bar"
    '';
  };

  # Tests that we can use the netrcPhase and add curl flags
  flag-appending-netrcPhase-curlOptsList = testFlagAppending {
    name = "test-fetchurl-flag-appending-netrcPhase-curlOptsList";
    netrcPhase = ''
      touch netrc
      curlOptsList+=("--foo" "--bar")
    '';
  };

  # Tests that we can send custom headers with spaces in them
  header =
    let
      headerValue = "Test '\" <- These are some quotes";
    in
    testers.invalidateFetcherByDrvHash fetchurl {
      url = "https://httpbin.org/headers";
      sha256 = builtins.hashString "sha256" (headerValue + "\n");
      curlOptsList = [
        "-H"
        "Hello: ${headerValue}"
      ];
      postFetch = ''
        ${jq}/bin/jq -r '.headers.Hello' $out | ${moreutils}/bin/sponge $out
      '';
    };

  # Tests that hashedMirrors works
  hashedMirrors = testers.invalidateFetcherByDrvHash fetchurl {
    # Make sure that we can only download from hashed mirrors
    url = "http://broken";
    # A file with this hash is definitely on tarballs.nixos.org
    sha256 = "1j1y3cq6ys30m734axc0brdm2q9n2as4h32jws15r7w5fwr991km";

    # No chance
    curlOptsList = [
      "--retry"
      "0"
    ];
  };

  # Tests that multiple hashedMirrors are handled correctly
  multipleHashedMirrors =
    let
      fetchurlWithBrokenMirror = fetchurl.override (prevArgs: {
        hashedMirrors = [ "http://brokenMirror" ] ++ prevArgs.hashedMirrors;
      });
    in
    testers.invalidateFetcherByDrvHash fetchurlWithBrokenMirror {
      # Make sure that we can only download from hashed mirrors
      url = "http://broken";
      # A file with this hash is definitely on tarballs.nixos.org
      sha256 = "1j1y3cq6ys30m734axc0brdm2q9n2as4h32jws15r7w5fwr991km";

      # No chance
      curlOptsList = [
        "--retry"
        "0"
      ];
    };

  # Tests that mirrors provided via NIX_HASHED_MIRRORS are handled correctly
  # and that env.SSL_CERT_FILE is not clobbered
  hashedMirrorsFromEnv =
    let
      fetchurlWithOnlyEnvMirrors = fetchurl.override { hashedMirrors = [ ]; };
    in
    testers.invalidateFetcherByDrvHash fetchurlWithOnlyEnvMirrors {
      # Make sure that we can only download from hashed mirrors
      url = "http://broken";
      # A file with this hash is definitely on tarballs.nixos.org
      sha256 = "1j1y3cq6ys30m734axc0brdm2q9n2as4h32jws15r7w5fwr991km";

      derivationArgs.env.NIX_HASHED_MIRRORS = "http://brokenMirror https://tarballs.nixos.org";

      # No chance
      curlOptsList = [
        "--retry"
        "0"
      ];
    };

  # Tests that downloadToTemp works with hashedMirrors
  no-skipPostFetch = testers.invalidateFetcherByDrvHash fetchurl {
    # Make sure that we can only download from hashed mirrors
    url = "http://broken";
    # A file with this hash is definitely on tarballs.nixos.org
    sha256 = "1j1y3cq6ys30m734axc0brdm2q9n2as4h32jws15r7w5fwr991km";

    # No chance
    curlOptsList = [
      "--retry"
      "0"
    ];

    downloadToTemp = true;
    # Usually postFetch is needed with downloadToTemp to populate $out from
    # $downloadedFile, but here we know that because the URL is broken, it will
    # have to fallback to fetching the previously-built derivation from
    # tarballs.nixos.org, which provides pre-built derivation outputs.
  };

  # Tests that showURLs writes the expected URLs to $out
  showURLs-urls-mirrors = testers.invalidateFetcherByDrvHash fetchurl (finalAttrs: {
    name = "test-fetchurl-showURLs-urls-mirrors";
    showURLs = true;
    urls = [
      "http://broken"
    ]
    ++ hello.src.urls;
    hash =
      let
        hashAlgo = lib.head (lib.splitString "-" lib.fakeHash);
      in
      hashAlgo
      + ":"
      + builtins.hashString hashAlgo (
        lib.concatStringsSep " " (lib.concatMap fetchurl.resolveUrl finalAttrs.urls) + "\n"
      );
  });

  # Tests that multiple URLs are tried until we find a working one
  urls-simple = testers.invalidateFetcherByDrvHash fetchurl {
    name = "test-fetchurl-urls-simple";
    urls = [
      "http://broken"
      hello.src.resolvedUrl
    ];
    hash = hello.src.outputHash;
  };

  # Tests that build-time resolved URLs are the same as evaluation-resolved URLs
  urls-mirrors = testers.invalidateFetcherByDrvHash fetchurl (finalAttrs: {
    name = "test-fetchurl-urls-mirrors";
    urls = [
      "http://broken"
    ]
    ++ hello.src.urls;
    hash = hello.src.outputHash;
    postFetch = hello.postFetch or "" + ''
      if ! diff -u ${
        builtins.toFile "urls-resolved-by-eval" (
          lib.concatStringsSep "\n" (lib.concatMap fetchurl.resolveUrl finalAttrs.urls) + "\n"
        )
      } <(printf '%s\n' "''${resolvedUrls[@]}"); then
        echo "ERROR: fetchurl: build-time-resolved URLs \`urls' differ from the evaluation-resolved URLs." >&2
        exit 1
      fi
    '';
  });

  # Tests that alternative mirror URLs can be provided via the NIX_MIRRORS_* environment variables.
  # NIX_MIRRORS_ variables for known mirrors are added to impureEnvVars.
  urls-env-mirrors = testers.invalidateFetcherByDrvHash fetchurl (finalAttrs: {
    name = "test-fetchurl-urls-env-mirrors";
    inherit (hello.src) urls;
    hash = hello.src.outputHash;
    derivationArgs.env = {
      # Two mirrors taken from the mirrors.nix file
      NIX_MIRRORS_gnu = toString [
        "https://ftp.nluug.nl/pub/gnu/"
        "https://mirrors.kernel.org/gnu/"
      ];
    };

    curlOptsList = [
      "--retry"
      "0"
    ];

    postFetch = hello.postFetch or "" + ''
      if ! diff -u ${builtins.toFile "urls-resolved-by-hand" ''
        https://ftp.nluug.nl/pub/gnu/hello/hello-${hello.version}.tar.gz
        https://mirrors.kernel.org/gnu/hello/hello-${hello.version}.tar.gz
      ''} <(printf '%s\n' "''${resolvedUrls[@]}"); then
        echo "ERROR: fetchurl: build-time-resolved URLs \`urls' differ from the manually resolved URLs." >&2
        exit 1
      fi
    '';
  });

  # Tests that a download which stops sending data fails instead of
  # hanging the build
  stall-limit =
    testers.invalidateFetcherByDrvHash
      (fetchurlWithMockCurl ''
        if [[ " $* " != *" --speed-limit 1 --speed-time 300 "* ]]; then
          echo "curl-mock: no stall limit" >&2
          exit 1
        fi
        touch "$out"
      '')
      {
        name = "test-fetchurl-stall-limit";
        url = "https://www.example.com/source";
        hash = emptyFile.outputHash;
        recursiveHash = true;
      };

  # Tests that a failed download resumes while it makes progress, whether
  # the transfer was cut off (18) or stalled (28)
  partial-download-resumes =
    testers.invalidateFetcherByDrvHash
      (fetchurlWithMockCurl ''
        printf 'part%s\n' "$call" >> "$out"
        case "$call" in
        1) exit 18 ;;
        2) exit 28 ;;
        esac
      '')
      {
        name = "test-fetchurl-partial-download-resumes";
        url = "https://www.example.com/source";
        sha256 = builtins.hashString "sha256" "part1\npart2\npart3\n";
      };

  # Tests that a download which moves no data is not resumed
  partial-download-gives-up = testGivesUp {
    name = "partial-download-gives-up";
    answer = "exit 18";
  };

  # Tests that a download is resumed until it stops growing, and no further
  partial-download-stops-growing = testGivesUp {
    name = "partial-download-stops-growing";
    answer = ''
      if ((call == 1)); then
        printf data >> "$out"
      fi
      exit 18
    '';
    calls = 2;
    log = [ "error: download of https://www.example.com/source stopped at 4 bytes" ];
  };

  # Tests that what an earlier url left behind does not count as progress
  # of the next one
  next-url-gives-up = testGivesUp {
    name = "next-url-gives-up";
    urls = [
      "https://www.example.com/source"
      "https://www.example.org/source"
    ];
    answer = ''
      case "$call" in
      # the first url sends some data, then nothing more
      1) printf data >> "$out"; exit 18 ;;
      2) exit 18 ;;
      # the second url refuses the connection
      *) exit 7 ;;
      esac
    '';
    calls = 3;
    log = [ "error: download of https://www.example.com/source stopped at 4 bytes" ];
  };

  # Tests that an HTTP error is not resumed, even after some data
  http-error-gives-up = testGivesUp {
    name = "http-error-gives-up";
    answer = ''
      printf x >> "$out"
      exit 22
    '';
  };
}
