{
  lib,
  stdenv,
  fetchFromGitHub,
  flutter347,
  corrosion,
  rustPlatform,
  cargo,
  rustc,
  jdk,
  udev,
  zlib,
  cmake,
  copyDesktopItems,
  makeDesktopItem,
  runCommand,
  writeText,
  pkg-config,
  dbus,
  aws-lc,
}:

let
  zlib-root = runCommand "zlib-root" { } ''
    mkdir $out
    ln -s ${zlib.dev}/include $out/include
    ln -s ${zlib}/lib $out/lib
  '';

  pname = "intiface-central";

  version = "3.2.2+46";

  src = fetchFromGitHub {
    owner = "intiface";
    repo = "intiface-central";
    tag = "v${version}";
    hash = "sha256-NBehtWsJAcWLd90WpXf8BNZ7KEJvp/lS1kwJ3W0KYGo=";
  };

  rustDep = rustPlatform.buildRustPackage {
    inherit pname version src;

    sourceRoot = "${src.name}/rust";

    preBuild = ''
      chmod +w ../..
      ln -s ${buttplug} ../../buttplug
    '';

    cargoHash = "sha256-IpIA9w+NkM9fyL/a6p1thBpwtNnPElV4YlkndbkxZ+A=";

    nativeBuildInputs = [
      pkg-config
      cmake
    ];

    buildInputs = [
      dbus
      udev
      aws-lc
    ];

    passthru.libraryPath = "lib/librust_lib_intiface_central.so";
  };

  buttplug_dart = fetchFromGitHub {
    owner = "buttplugio";
    repo = "buttplug_dart";
    tag = "v1.0.0";
    hash = "sha256-nm9TdEL9+80hCbaPnpAJTQ0w1t40vWYcxyilQTwvEBU=";
  };

  buttplug = fetchFromGitHub {
    owner = "buttplugio";
    repo = "buttplug";
    tag = "intiface-engine-5.0.4";
    hash = "sha256-OUEeW7izB3p4YM3iy6t57XlEvtRidkQfemyCHQDZuwQ=";
  };
in
flutter347.buildFlutterApplication {
  inherit pname version src;

  patches = [
    ./corrosion.patch
  ];

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  gitHashes.buttplug = "sha256-nm9TdEL9+80hCbaPnpAJTQ0w1t40vWYcxyilQTwvEBU=";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    sourceRoot = "${src.name}/rust";
    hash = rustDep.cargoHash;
  };

  cargoRoot = "rust";

  customSourceBuilders = {
    rust_lib_intiface_central =
      { version, src, ... }:
      stdenv.mkDerivation {
        pname = "rust_lib_intiface_central";
        inherit version src;
        inherit (src) passthru;

        postPatch =
          let
            fakeCargokitCmake = writeText "FakeCargokit.cmake" ''
              function(apply_cargokit target manifest_dir lib_name any_symbol_name)
                set("''${target}_cargokit_lib" ${rustDep}/${rustDep.passthru.libraryPath} PARENT_SCOPE)
              endfunction()
            '';
          in
          ''
            cp ${fakeCargokitCmake} rust_builder/cargokit/cmake/cargokit.cmake
          '';

        installPhase = ''
          runHook preInstall

          cp -r . "$out"

          runHook postInstall
        '';
      };
  };

  preConfigure = ''
    export CMAKE_PREFIX_PATH="${corrosion}:$CMAKE_PREFIX_PATH"
  '';

  nativeBuildInputs = [
    corrosion
    rustPlatform.cargoSetupHook
    cargo
    rustc
    copyDesktopItems
  ];

  buildInputs = [
    jdk
    udev
    aws-lc
  ];

  env.ZLIB_ROOT = zlib-root;

  preBuild = ''
    chmod +w ..
    ln -s ${buttplug_dart} ../buttplug_dart
    ln -s ${buttplug} ../buttplug
  '';

  # without this, only the splash screen will be shown
  extraWrapProgramArgs = [
    "--set"
    "FRB_DART_LOAD_EXTERNAL_LIBRARY_NATIVE_LIB_DIR"
    "${placeholder "out"}/app/intiface-central/lib"
  ];

  postInstall = ''
    install -Dm644 $out/app/intiface-central/data/flutter_assets/assets/icons/intiface_central_icon.png $out/share/icons/hicolor/512x512/apps/intiface-central.png
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    install -Dm644 linux/com.nonpolynomial.intiface_central.metainfo.xml -t $out/share/metainfo
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    install -Dm644 linux/com.nonpolynomial.intiface_central.metainfo.xml -t $out/share/metainfo
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "intiface-central";
      exec = "intiface_central";
      icon = "intiface-central";
      comment = "Intiface Central (Buttplug Frontend) Application for Desktop";
      desktopName = "Intiface Central";
    })
  ];

  passthru.updateScript = ./update.sh;

  meta = {
    mainProgram = "intiface_central";
    description = "Intiface Central (Buttplug Frontend) Application for Desktop";
    homepage = "https://intiface.com/";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ _999eagle ];
    platforms = lib.platforms.linux;
  };
}
