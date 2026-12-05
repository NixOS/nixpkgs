{
  lib,
  flutter347,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  writeText,
  pkg-config,
  cmake,

  webkitgtk_4_1,
  gtk3,
  libxkbcommon,
  wayland,
  mimalloc,
  keybinder3,

  mpv-unwrapped,
  libdovi,
  libdvdcss,
  libunwind,
}:

let
  pname = "commet-chat";
  version = "0.5.2";

  src = fetchFromGitHub {
    owner = "commetchat";
    repo = "commet";
    tag = "v${version}";
    hash = "sha256-haJhHPUOAC/S7NGK4u3X0gPBHhKJ7kuiZY7sUJp1JUk=";
    fetchSubmodules = true;
    leaveDotGit = true;

    # For the git hash property in about page
    postFetch = ''
      cd $out
      git rev-parse HEAD | head -c 7 > $out/GIT_HASH
      find $out -name .git -print0 | xargs -0 rm -rf
    '';
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;

    sourceRoot = src.name;

    hash = "sha256-s/+S8xY6mCYEoexazpOmUXRQEw89Bk6muHasQxuVjKg=";
  };

  rustDep = rustPlatform.buildRustPackage {
    inherit pname version src;

    sourceRoot = "${src.name}/rust/rust";

    inherit cargoDeps;

    prePatch = ''
      cp ../../Cargo.lock Cargo.lock
    '';

    env.CARGO_TARGET_DIR = "target";

    nativeBuildInputs = [
      pkg-config
      cmake
    ];

    buildInputs = [
      webkitgtk_4_1
      gtk3
      libxkbcommon
      wayland
    ];

    passthru.libraryPath = "lib/librust_lib_commet.so";
  };

  fakeCargokitCmake = writeText "FakeCargokit.cmake" ''
    function(apply_cargokit target manifest_dir lib_name any_symbol_name)
      set("''${target}_cargokit_lib" ${rustDep}/${rustDep.passthru.libraryPath} PARENT_SCOPE)
    endfunction()
  '';
in
flutter347.buildFlutterApplication (finalAttrs: {
  inherit pname version src;

  sourceRoot = "${finalAttrs.src.name}/commet";

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  gitHashes = {
    calendar_view = "sha256-tGAMK89VsgqfKQy+t8x5zl6dbQEf5h4HxSUR8crB1oM=";
    desktop_drop = "sha256-fbXnscVwUsIrVwNhAOwHKedskIxg+VNYqTTejGTwQzo=";
    desktop_webview_window = "sha256-EOh5QoOuAxiYn0IcdxY7taN2Twu8GshY9zAoGCztPnA=";
    dynamic_color = "sha256-4zSTiXplkBjtPtzssj3VaHTVo9YlYKNTMLgBIM5MMe4=";
    flutter_highlighter = "sha256-Y84Besir3gu1RnQt9YoE0GyIJLLZ6H0Kki/Wf6z6QMg=";
    flutter_html = "sha256-576KYoYB4sZeavcAS8V5rjDG9hezYlN2Q4zlyvBOouw=";
    flutter_local_notifications = "sha256-AgvvFoJgos/gsTwcLGX/CxbHauWiH3OHksqtF0Dauuw=";
    flutter_local_notifications_linux = "sha256-AgvvFoJgos/gsTwcLGX/CxbHauWiH3OHksqtF0Dauuw=";
    launcher_entry = "sha256-T/zQRvY6jOKroMrhVwBtsoSm2xCFjOd5jsJC0PA4cpc=";
    markdown = "sha256-2rEMNJM9Vy7LrFLt30/Z3pyqERTYJei9D3mgOAAvVPg=";
    matrix = "sha256-YEtP8n557pm0nNv3zHXIjLJCUG21PA8U7uPPpzxm0YY=";
    matrix_dart_sdk_drift_db = "sha256-TiBswdWhJRPN3SnQKnzhuzPga+t9AMJajSOd7j4XU64=";
    signal_sticker_api = "sha256-L00iG1Qf0x0S3RvUfHle0XOINnp2fdAH46hwu8WREeY=";
    starfield = "sha256-ebVRyVkyLfHCC6EBmx5evXL1U71S3tgCMo1yLWlIcw4=";
  };

  buildInputs = [
    webkitgtk_4_1
    mimalloc
    keybinder3

    mpv-unwrapped
    libdovi
    libdvdcss
    libunwind
  ]
  ++ mpv-unwrapped.buildInputs;

  env.COMMET_PROD = 1;

  targetFlutterPlatform = "linux";

  customSourceBuilders = {
    rust_lib_commet =
      { version, src, ... }:
      stdenv.mkDerivation {
        pname = "rust_lib_commet";
        inherit version src;
        inherit (src) passthru;

        postPatch = ''
          pushd ${src.passthru.packageRoot}
          cp ${fakeCargokitCmake} cargokit/cmake/cargokit.cmake
          popd
        '';

        installPhase = ''
          runHook preInstall

          cp -r . "$out"

          runHook postInstall
        '';
      };
  };

  # The original codegen.dart hardcodes flutter calls inside, so the patch basically rewrites the codegen script forcing nix.
  patches = [
    ./fix-hardcoded-flutter-cmd.patch
  ];

  flutterBuildFlags = [
    "--dart-define=BUILD_MODE=release"
    "--dart-define=PLATFORM=linux"
    "--dart-define=VERSION_TAG=v${finalAttrs.version}"
    "--dart-define=BUILD_DETAIL=${stdenv.hostPlatform.system}"
  ];

  preBuild = ''
    export flutterBuildFlags="$flutterBuildFlags --dart-define=GIT_HASH=$(cat ../GIT_HASH)"

    packageRun intl_utils -e generate
    dart run --packages=.dart_tool/package_config.json scripts/codegen.dart
    packageRun intl_translation -e generate_from_arb \
      --sources-list-file /build/source/commet/lib/generated/l10n/sources_list_file.txt \
      --translations-list-file /build/source/commet/lib/generated/l10n/arb_list_file.txt \
      --output-dir=lib/generated/l10n
    packageRun build_runner build --delete-conflicting-outputs
  '';

  extraWrapProgramArgs = [
    "--suffix"
    "LD_LIBRARY_PATH"
    ":"
    "${placeholder "out"}/app/commet-chat/lib"
  ];

  postInstall = ''
    mkdir -p $out/share/applications
    install -Dm644 \
      linux/debian/usr/share/applications/chat.commet.commetapp.desktop \
      $out/share/applications/
    substituteInPlace $out/share/applications/chat.commet.commetapp.desktop \
      --replace-fail "/usr/lib/chat.commet.commetapp/commet" "commet"

    mkdir -p $out/share/icons
    cp -r linux/debian/usr/share/icons/hicolor $out/share/icons/hicolor
  '';

  meta = {
    homepage = "https://commet.chat";
    description = "Client for Matrix focused on providing a feature rich experience while maintaining a simple interface";
    platforms = lib.platforms.linux;
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ ckgxrg ];
    mainProgram = "commet";
  };
})
