{
  lib,
  stdenv,
  fetchurl,
  unzip,
  versionCheckHook,
  runCommand,
  cctools,
  darwin,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dart";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.14.0";
=======
<<<<<<< HEAD
  version = "3.14.0";
=======
  version = "3.14.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.14.3";
=======
  version = "3.14.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src =
    let
      selectSystem =
        attrs:
        attrs.${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
      system = selectSystem {
        x86_64-linux = "linux-x64";
        aarch64-linux = "linux-arm64";
        riscv64-linux = "linux-riscv64";
        aarch64-darwin = "macos-arm64";
      };
      hash = selectSystem {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        x86_64-linux = "sha256-kPf9df4h4WQ3d434gvKAkQ2bvUgJyQAk8h3oJDXd7R0=";
        aarch64-linux = "sha256-K7mhlBjO2Nn1zJ5/qi3LvH3JOIKyh7jNjbhZ76GRyIg=";
        riscv64-linux = "sha256-xv/dbLYKIxYR7keqOtdE82lJ93YYw2rcHLulh3BQ6vU=";
        aarch64-darwin = "sha256-hM5+UPGKck1qKbM69cShaxYOn7ZGIuEtV1s8njQgUJs=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
        x86_64-linux = "sha256-ZI696WKqszQJnctfm7vOfFjnuJo0OuiygpDJcjv6vgI=";
        aarch64-linux = "sha256-1GF5dmj1RF0o7zHy1QCthRSY3e91oYDLPeyl56Lfbpo=";
        riscv64-linux = "sha256-SdIdJYeQj69MD8waL3eaYlmQfA/S9GuRTZOFcDiU43Q=";
        aarch64-darwin = "sha256-iC2yfl92qy96QN7jaIRUO9alomv4XTVTh/8lq3TueEQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        x86_64-linux = "sha256-kPf9df4h4WQ3d434gvKAkQ2bvUgJyQAk8h3oJDXd7R0=";
        aarch64-linux = "sha256-K7mhlBjO2Nn1zJ5/qi3LvH3JOIKyh7jNjbhZ76GRyIg=";
        riscv64-linux = "sha256-xv/dbLYKIxYR7keqOtdE82lJ93YYw2rcHLulh3BQ6vU=";
        aarch64-darwin = "sha256-hM5+UPGKck1qKbM69cShaxYOn7ZGIuEtV1s8njQgUJs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };
    in
    fetchurl {
      url = "https://storage.googleapis.com/dart-archive/channels/${
        if lib.strings.hasSuffix ".beta" finalAttrs.version then "beta" else "stable"
      }/release/${finalAttrs.version}/sdk/dartsdk-${system}-release.zip";
      inherit hash;
    };

  nativeBuildInputs = [ unzip ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall

    rm LICENSE README revision
    cp -R . $out
  ''
  + lib.optionalString (stdenv.hostPlatform.isLinux) ''
    find $out/bin -type f -executable | while read f; do
      if patchelf --print-interpreter "$f" >/dev/null 2>&1; then
        patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
                 --set-rpath "${lib.makeLibraryPath [ (lib.getLib stdenv.cc.cc) ]}" "$f"
      fi
    done
  ''
  + ''
    runHook postInstall
  '';

  dontStrip = true;

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  __structuredAttrs = true;

  passthru = {
    fetchGitHashesScript = ./fetch-git-hashes.py;
    updateScript = ./update.sh;
    tests = {
      testCreate =
        runCommand "dart-test-create"
          {
            nativeBuildInputs = [ finalAttrs.finalPackage ];
            strictDeps = true;
            __structuredAttrs = true;
          }
          ''
            PROJECTNAME="dart_test_project"
            dart create --no-pub $PROJECTNAME

            [[ -d $PROJECTNAME ]]
            [[ -f $PROJECTNAME/bin/$PROJECTNAME.dart ]]
            touch $out
          '';

      testCompile =
        runCommand "dart-test-compile"
          {
            nativeBuildInputs = [
              finalAttrs.finalPackage
            ]
            ++ lib.optionals stdenv.hostPlatform.isDarwin [
              cctools
              darwin.sigtool
            ];
            strictDeps = true;
            __structuredAttrs = true;
          }
          ''
            HELLO_MESSAGE="Hello, world!"
            echo "void main() => print('$HELLO_MESSAGE');" > hello.dart
            dart compile exe hello.dart
            PROGRAM_OUT=$(./hello.exe)

            [[ "$PROGRAM_OUT" == "$HELLO_MESSAGE" ]]
            touch $out
          '';
    };
  };

  meta = {
    homepage = "https://dart.dev";
    maintainers = [ ];
    description = "Scalable programming language, with robust libraries and runtimes, for building web, server, and mobile apps";
    longDescription = ''
      Dart is a class-based, single inheritance, object-oriented language
      with C-style syntax. It offers compilation to JavaScript, interfaces,
      mixins, abstract classes, reified generics, and optional typing.
    '';
    mainProgram = "dart";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
      "riscv64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.bsd3;
    teams = [ lib.teams.flutter ];
  };
})
