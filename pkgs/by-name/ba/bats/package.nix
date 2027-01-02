{
  resholve,
  lib,
  stdenv,
  fetchFromGitHub,
  bash,
  coreutils,
  gnugrep,
  ncurses,
  findutils,
  hostname,
  parallel,
  flock,
  procps,
  bats,
  lsof,
  callPackages,
  symlinkJoin,
  makeWrapper,
  runCommand,
  writeText,
  doInstallCheck ? true,
  # packages that use bats (for update testing)
  bash-preexec,
  kikit,
  locate-dominating-file,
  packcc,
  python3, # just for testing bats-file
}:

let
  libraries = callPackages ./libraries.nix { };
in
resholve.mkDerivation (finalAttrs: {
  pname = "bats";
  version = "1.14.0";

  src = fetchFromGitHub {
    owner = "bats-core";
    repo = "bats-core";
    rev = "v${finalAttrs.version}";
    hash = "sha256-pUuSjXxMCFLlsTvErgerHLnaQmcA9eXuKZKRkuOGJ8k=";
  };

  patchPhase = ''
    patchShebangs .
  '';

  installPhase = ''
    ./install.sh $out
  '';

  solutions = {
    bats = {
      scripts = [
        "bin/bats"
        "libexec/bats-core/*"
        "lib/bats-core/*"
      ];
      interpreter = "${bash}/bin/bash";
      inputs = [
        bash
        coreutils
        gnugrep
        ncurses
        findutils
        hostname
        parallel
        flock
        "lib/bats-core"
        "libexec/bats-core"
        procps
      ];
      fake = {
        external = [
          "greadlink"
          "shlock"
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [
          "pkill" # procps doesn't supply this on darwin
        ];
      };
      fix = {
        "$BATS_ROOT" = [ "${placeholder "out"}" ];
        "$BATS_LIBDIR" = [ "lib" ];
        "$BATS_LIBEXEC" = [ "${placeholder "out"}/libexec/bats-core" ];
      };
      keep = {
        "${placeholder "out"}/libexec/bats-core/bats" = true;
        source = [
          "${placeholder "out"}/lib/bats-core/validator.bash"
          "${placeholder "out"}/lib/bats-core/preprocessing.bash"
          "$BATS_TEST_SOURCE"
          "${placeholder "out"}/lib/bats-core/tracing.bash"
          "${placeholder "out"}/lib/bats-core/test_functions.bash"
          "$library_load_path"
          "${placeholder "out"}/lib/bats-core/common.bash"
          "${placeholder "out"}/lib/bats-core/semaphore.bash"
          "${placeholder "out"}/lib/bats-core/formatter.bash"
          "${placeholder "out"}/lib/bats-core/warnings.bash"
          "$setup_suite_file" # via cli arg
        ];
        "$interpolated_report_formatter" = true;
        "$interpolated_formatter" = true;
        "$pre_command" = true;
        "$BATS_TEST_NAME" = true;
        "${placeholder "out"}/libexec/bats-core/bats-exec-test" = true;
        "$BATS_LINE_REFERENCE_FORMAT" = "comma_line";
        "$BATS_LOCKING_IMPLEMENTATION" = "${flock}/bin/flock";
        "$parallel_binary_name" = "${parallel}/bin/parallel";
        "${placeholder "out"}/libexec/bats-core/bats-preprocess" = true;
      };
      execer = [
        /*
          both blatant lies for expedience; these can certainly exec args
          they may be safe here, because they may always run things that
          are ultimately in libexec?
          TODO: handle parallel and flock in binlore/resholve
        */
        "cannot:${parallel}/bin/parallel"
        "cannot:${flock}/bin/flock"

        "cannot:libexec/bats-core/bats-preprocess"

        # these do exec, but other internal files
        "cannot:libexec/bats-core/bats-exec-file"
        "cannot:libexec/bats-core/bats-exec-suite"
        "cannot:libexec/bats-core/bats-gather-tests"

        "cannot:${procps}/bin/ps"
      ]
      ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
        # checked invocations for exec
        "cannot:${procps}/bin/pkill"
      ];
    };
  };

  passthru.libraries = libraries;

  passthru.withLibraries =
    selector:
    symlinkJoin {
      name = "bats-with-libraries-${finalAttrs.version}";

      paths = [
        bats
      ]
      ++ selector bats.libraries;

      nativeBuildInputs = [
        makeWrapper
      ];

      postBuild = ''
        wrapProgram "$out/bin/bats" \
          --suffix BATS_LIB_PATH : "$out/share/bats"
      '';

      meta = removeAttrs finalAttrs.meta [ "position" ];
    };

  passthru.tests =
    let
      testBatsLibrary =
        name: library:
        stdenv.mkDerivation {
          name = "test-${library.name}-${bats.version}";

          src = library.src;
          patches = library.patches;

          dontBuild = true;
          doCheck = true;

          nativeCheckInputs = [
            batsWithLibraries
            python3 # just for bats-file
          ];

          checkPhase = ''
            ${library.testPatch or ""}

            echo global test patch for lib/*.bash test*/*.*
            grep -n '/var/tmp' lib/*.bash test*/*.* || echo no "/var/tmp" hits1
            grep -n '/tmp/' lib/*.bash test*/*.* || echo no "/tmp/" hits1

            substituteInPlace lib/*.bash test*/*.* --replace-quiet '/var/tmp' '$TMPDIR' --replace-quiet '/tmp/' '$TMPDIR/'

            bats test*/
            touch "$out"
          '';

          meta = removeAttrs finalAttrs.meta [ "position" ];
        };
      testScript = writeText "bats-libraries-test-script" ''
        setup() {
          bats_load_library bats-support
          bats_load_library bats-assert
          bats_load_library bats-file
          bats_load_library bats-detik/detik.bash

          bats_require_minimum_version 1.5.0

          TEST_TEMP_DIR="$(temp_make --prefix 'nixpkgs-bats-test')"
        }

        teardown() {
          temp_del "$TEST_TEMP_DIR"
        }

        @test echo_hi {
          run -0 echo hi
          assert_output "hi"
        }

        @test cp_failure {
          run ! cp
          assert_line --index 0 "cp: missing file operand"
          assert_line --index 1 "Try 'cp --help' for more information."
        }

        @test file_exists {
          echo "hi" > "$TEST_TEMP_DIR/hello.txt"
          assert_file_exist "$TEST_TEMP_DIR/hello.txt"
          run cat "$TEST_TEMP_DIR/hello.txt"
          assert_output "hi"
        }
      '';
      batsWithLibraries = bats.withLibraries (p: [
        p.bats-support
        p.bats-assert
        p.bats-file
        p.bats-detik
      ]);
    in
    {
      libraries = runCommand "${bats.name}-with-libraries-test" { } ''
        ${lib.getExe batsWithLibraries} "${testScript}"
        touch "$out"
      '';

      upstream = bats.unresholved.overrideAttrs (old: {
        name = "${bats.name}-tests";
        dontInstall = true; # just need the build directory
        # after 411981, make-symlinks-relative breaks a parallelization test:
        # "setup_file is not over parallelized"
        dontRewriteSymlinks = true;
        nativeInstallCheckInputs = [
          ncurses
          parallel # skips some tests if it can't detect
          flock # skips some tests if it can't detect
          procps
        ]
        ++ lib.optionals stdenv.hostPlatform.isDarwin [ lsof ];
        inherit doInstallCheck;
        installCheckPhase = ''
          # TODO: cut if https://github.com/bats-core/bats-core/issues/418 allows
          sed -i '/test works even if PATH is reset/a skip "disabled for nix build"' test/bats.bats

          # skip tests that assume bats `install.sh` will be in BATS_ROOT
          rm test/root.bats

        ''
        + (lib.optionalString stdenv.hostPlatform.isDarwin ''
          # skip new timeout tests which are failing on macOS for unclear reasons
          # This might relate to procps not having a pkill?
          rm test/timeout.bats
        '')
        + ''

          # test generates file with absolute shebang dynamically
          substituteInPlace test/install.bats --replace \
            "/usr/bin/env bash" "${bash}/bin/bash"

          ${bats}/bin/bats test
          touch $out
        '';
      });

      # to see when updates would break things, include packages
      # that use nixpkgs' bats for testing (as long as they
      # aren't massive builds)
      inherit bash-preexec locate-dominating-file;
      resholve = resholve.tests.cli;
    }
    // lib.optionalAttrs (!stdenv.hostPlatform.isDarwin) {
      # TODO:
      # - kikit's kicad dependency is marked broken on darwin atm
      #   may be able to fold this up if that resolves.
      # - packcc's tests currently broken on darwin (apr 2026)
      inherit kikit packcc;
    }
    // builtins.mapAttrs testBatsLibrary libraries;

  meta = {
    homepage = "https://github.com/bats-core/bats-core";
    description = "Bash Automated Testing System";
    longDescription = ''
      Bats can be extended with libraries. The available libraries are:

      ${builtins.concatStringsSep "\n" (lib.mapAttrsToList (name: library: "- `${name}`") libraries)}

      An example of building this package with a few libraries:
      ```nix
      bats.withLibraries (p: [
        p.bats-assert
        p.bats-support
      ])
      ```
    '';
    mainProgram = "bats";
    maintainers = with lib.maintainers; [ abathur ];
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
