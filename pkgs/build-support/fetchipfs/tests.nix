{
  lib,
  testers,
  fetchipfs,
  writeShellScriptBin,
  runCommand,
  ...
}:
let
  # fetchipfs whose curl runs `answer` for each download, with the call
  # number in `call` and the --output file in `target`. `daemon` decides
  # whether the probe for a local IPFS daemon finds one, and `daemonStops`
  # whether it is gone after the first download call.
  fetchipfsWithMockCurl =
    {
      daemon,
      daemonStops ? false,
      answer,
    }:
    fetchipfs.override {
      curl = writeShellScriptBin "curl" ''
        set -eu -o pipefail
        target=
        prev=
        for arg; do
          case "$arg" in
          --head)
            ${lib.optionalString daemonStops ''[[ -e "$NIX_BUILD_TOP/curl-calls" ]] && exit 7''}
            ${if daemon then "exit 0" else "exit 7"}
            ;;
          esac
          if [[ "$prev" == --output ]]; then
            target=$arg
          fi
          prev=$arg
        done
        echo >> "$NIX_BUILD_TOP/curl-calls"
        call=$(wc -l < "$NIX_BUILD_TOP/curl-calls")
        echo "curl-mock: call $call: $*" >&2
        ${answer}
      '';
    };

  # Not fixed-output: the tests check the build, not a hash.
  unfixed =
    drv:
    drv.overrideAttrs {
      outputHash = null;
      outputHashAlgo = null;
      outputHashMode = null;
    };

  # A fetch whose curl runs `answer` and that must fail after `calls`
  # download calls.
  testGivesUp =
    {
      daemon,
      url ? "",
      answer ? "exit 18",
      calls ? 1,
    }:
    testers.testBuildFailure' {
      drv = unfixed (
        (fetchipfsWithMockCurl {
          inherit daemon;
          answer = ''
            # Stop a builder that would retry forever with an HTTP error,
            # which it never resumes after.
            if ((call > 10)); then
              exit 22
            fi
            ${answer}
          '';
        })
          {
            ipfs = "QmTestFetchipfsGivesUp";
            inherit url;
            hash = lib.fakeHash;
          }
      );
      expectedBuilderLogEntries = [
        "curl-mock: call ${toString calls}:"
        "cannot download"
      ];
      script = ''
        if grep -q "curl-mock: call ${toString (calls + 1)}:" "$failed/testBuildFailure.log"; then
          nixErrorLog "retried a download that made no progress"
          exit 1
        fi
      '';
    };

  helloTar = runCommand "hello.tar" { } ''
    echo hello > hello
    tar --owner=0 --group=0 --mtime=@0 -cf "$out" hello
  '';
in
{
  # Tests that a download from the given url which moves no data is not
  # resumed
  url-gives-up = testGivesUp {
    daemon = false;
    url = "https://www.example.com/hello.tar";
  };

  # Tests that a download from the given url is resumed until it stops
  # growing, and no further
  url-stops-growing = testGivesUp {
    daemon = false;
    url = "https://www.example.com/hello.tar";
    answer = ''
      if ((call == 1)); then
        printf data >> "$target"
      fi
      exit 18
    '';
    calls = 2;
  };

  # Tests that a download from a local IPFS daemon which moves no data is
  # not resumed
  daemon-gives-up = testGivesUp { daemon = true; };

  # Tests that a cut-off download from the given url resumes, and is
  # unpacked by the name in the url
  url-resumes =
    let
      fetched = unfixed (
        (fetchipfsWithMockCurl {
          daemon = false;
          answer = ''
            if ((call == 1)); then
              head -c 100 ${helloTar} >> "$target"
              exit 18
            fi
            tail -c +101 ${helloTar} >> "$target"
          '';
        })
          {
            ipfs = "QmTestFetchipfsResumes";
            url = "https://www.example.com/dir/hello.tar?query#fragment";
            hash = lib.fakeHash;
          }
      );
    in
    runCommand "test-fetchipfs-url-resumes" { } ''
      [[ "$(< ${fetched})" == hello ]]
      touch "$out"
    '';

  # Tests that a download from a local IPFS daemon which is cut off falls
  # back to the given url, and leaves nothing behind in the output
  daemon-falls-back-to-url =
    let
      fetched = unfixed (
        (fetchipfsWithMockCurl {
          daemon = true;
          daemonStops = true;
          answer = ''
            case "$call" in
            # the daemon sends part of the tar, then nothing more
            1) head -c 100 ${helloTar} >> "$target"; exit 18 ;;
            2) exit 18 ;;
            # the url sends all of it
            *) cat ${helloTar} >> "$target" ;;
            esac
          '';
        })
          {
            ipfs = "QmTestFetchipfsFallsBack";
            url = "https://www.example.com/hello.tar";
            hash = lib.fakeHash;
          }
      );
    in
    runCommand "test-fetchipfs-daemon-falls-back-to-url" { } ''
      [[ "$(< ${fetched})" == hello ]]
      touch "$out"
    '';
}
