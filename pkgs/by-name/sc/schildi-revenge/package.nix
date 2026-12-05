{
  lib,
  stdenv,
  fetchFromGitHub,
  gradle_9,
  libGL,
  jetbrains,
  git,
  rustPlatform,
  pkg-config,
  aws-lc,
  sqlite,
  zstd,
  writeShellScriptBin,
}:

stdenv.mkDerivation (
  finalAttrs:
  let
    fakeCargo = writeShellScriptBin "cargo" ''
      echo "$@"

      function sdkCopy () {
        target=$(basename $(pwd))

        if [ $target == "matrix-rust-sdk" ]; then
          copySource=${matrix-rust-sdk}

        elif [ $target == "matrix-rust-rtc" ]; then
          copySource=${matrix-rust-rtc}
        else
          echo "$target is not a known target to build rust-ffi"
          exit -1
        fi

        cp -r $copySource/target ./
        chmod -R 755 ./target
      }

      function bindgenCopy () {
        target=$(basename $(pwd))

        if [ $target == "matrix-rust-sdk" ]; then
          copySource=${matrix-rust-sdk}
          copyTarget="matrixRustBindings"

        elif [ $target == "matrix-rust-rtc" ]; then
          copySource=${matrix-rust-rtc}
          copyTarget="rtcRustBindings"
        else
          echo "$target is not a known target to build kotlin-bindings"
          exit -1
        fi

        cp -r $copySource/build ../$copyTarget
        chmod -R 755 ../$copyTarget/build
      }

      if [ "$1" == "build" ]; then
          sdkCopy
      elif [ "$1" == "run" ]; then
          bindgenCopy
      else
          echo "unsupported build command"
          exit -1
      fi
    '';

    buildInputs = [
      aws-lc
      sqlite
      zstd
    ];

    env = {
      VERGEN_IDEMPOTENT = "true";
      ORG_GRADLE_PROJECT_releaseBuild = "true";
      ORG_GRADLE_PROJECT_buildTimestamp = "20${finalAttrs.version}";
    };
    matrix-rust-rtc = rustPlatform.buildRustPackage (f2: {
      name = "matrix-rust-rtc";
      src = finalAttrs.src;

      buildAndTestSubdir = f2.cargoRoot;
      cargoRoot = "./matrix-rust-rtc";
      cargoDeps = rustPlatform.fetchCargoVendor {
        inherit (f2) src cargoRoot;
        hash = "sha256-XmN7SMy2+1FURFCR6fcHXNXcBOzZyqXbOAMlOdiVirU=";
      };
      inherit env;

      nativeBuildInputs = [
        git
        pkg-config
      ];

      buildInputs = buildInputs;

      cargoBuildFlags = [
        "--package"
        "matrix-rtc-ffi"
      ];

      installPhase = ''
        install -d $out/target/debug $out/target/release
        install -d $out/build/generated/uniffi/kotlin

        cp ./target/${stdenv.hostPlatform.config}/release/libmatrix*  $out/target/release
      '';

      doCheck = false;

      fixupPhase = ''
        cd ./${f2.cargoRoot}
        cargo run --package uniffi-bindgen -- generate --no-format --library --language kotlin \
        --out-dir $out/build/generated/uniffi/jvm/kotlin  ../target/${stdenv.hostPlatform.config}/release/libmatrix_rtc_ffi.so

        cp ../target/debug/uniffi* $out/target/debug
      '';
    });

    matrix-rust-sdk = rustPlatform.buildRustPackage (f2: {
      name = "matrix-rust-sdk";
      src = finalAttrs.src;

      buildAndTestSubdir = f2.cargoRoot;
      cargoRoot = "./matrix-rust-sdk";
      cargoDeps = rustPlatform.fetchCargoVendor {
        inherit (f2) src cargoRoot;
        hash = "sha256-26N8ll2Bla+Gs/ON9kEeBRJKpnhvse0uI2UexyEGrtQ=";
      };
      inherit env;

      nativeBuildInputs = [
        git
        pkg-config
      ];

      buildInputs = buildInputs;

      cargoBuildFlags = [
        "--package"
        "matrix-sdk-ffi"
      ];

      installPhase = ''
        install -d $out/target/debug $out/target/release
        install -d $out/build/generated/uniffi/kotlin

        cp ./target/${stdenv.hostPlatform.config}/release/libmatrix*  $out/target/release
      '';

      doCheck = false;

      fixupPhase = ''
        cd ./${f2.cargoRoot}
        cargo run --package uniffi-bindgen -- generate --no-format --library --language kotlin \
        --out-dir $out/build/generated/uniffi/kotlin  ../target/${stdenv.hostPlatform.config}/release/libmatrix_sdk_ffi.so

        cp ../target/debug/uniffi* $out/target/debug
      '';
    });

  in
  {
    pname = "schildi-revenge";
    version = "26.11.22";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "SchildiChat";
      repo = "schildi-revenge";
      tag = "v${finalAttrs.version}";
      hash = "sha256-DwGGrlviLr5Sw0MY0zW3d0tqHxUZ58Pi529dHwLDGZ0=";
      fetchSubmodules = true;
    };
    inherit env;
    inherit buildInputs;

    nativeBuildInputs = [
      jetbrains.jdk-no-jcef
      gradle_9
      git
      pkg-config
      fakeCargo
    ];

    gradleBuildTask = "createReleaseDistributable";

    gradleUpdateScript = ''
      gradle createReleaseDistributable composeApp:kspCommonMainKotlinMetadata --write-verification-metadata sha256
    '';

    mitmCache = gradle_9.fetchDeps {
      pkg = finalAttrs.finalPackage;
      data = ./deps.json;
    };

    installPhase = ''
      runHook preInstall

      BUILD_DIR="composeApp/build/compose/binaries/main-release/app/schildichat-revenge"

      mkdir -p $out/share/{applications,icons/scalable}
      cp -r $BUILD_DIR/bin $out/bin
      cp -r $BUILD_DIR/lib $out/lib

      cp -r graphics/ic_launcher_foreground.svg $out/share/icons/scalable/ic_launcher.svg
      cp -r launcher/schildichat-revenge.desktop $out/share/applications

      runHook postInstall
    '';

    postFixup = ''
      patchelf $out/lib/app/libskiko-linux-*.so \
      --add-rpath ${lib.makeLibraryPath [ libGL ]}
    '';

    meta = {
      description = "Matrix client for desktop written in Kotlin and using the Matrix Rust SDK";
      mainProgram = "schildichat-revenge";
      platforms = lib.platforms.linux;
      license = lib.licenses.gpl3Only;
      homepage = "https://schildi.chat/revenge";
      sourceProvenance = with lib.sourceTypes; [
        fromSource
        binaryBytecode # mitm cache
      ];
      maintainers = with lib.maintainers; [
        _71rd
        xeni
      ];
    };
  }
)
