{
  lib,
  fetchFromGitHub,
  flutter347,
  buildGoModule,
  rustPlatform,
  stdenv,
  fetchpatch,
  replaceVars,
  zip,
  yq-go,
  dbip-asn-lite, # asn.mmdb
  v2ray-domain-list-community, # geosite.dat
  zashboard,
  keybinder3,
  libayatana-appindicator,
  makeDesktopItem,
  copyDesktopItems,
  runCommand,
  _experimental-update-script-combinators,
  nix-update-script,
}:

flutter347.buildFlutterApplication (finalAttrs: {
  pname = "bettbox";
  version = "1.20.3";

  src = fetchFromGitHub {
    owner = "appshubcc";
    repo = "Bettbox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GkF73GHeX7209F6BFPVDNI0lwwqI+UF3oz1yUh4VxUo=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  customSourceBuilders = {
    code_forge =
      { version, src, ... }:
      let
        rustDeps = finalAttrs.passthru.code_forge-rust;
      in
      stdenv.mkDerivation {
        pname = "code_forge";
        inherit version src;
        inherit (src) passthru;

        patches = [
          (replaceVars ./cargokit.patch { output_lib = "${rustDeps}/${rustDeps.passthru.libraryPath}"; })
        ];

        _structuredAttrs = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall
          cp -r . $out
          runHook postInstall
        '';
      };

    hotkey_manager_linux =
      { version, src, ... }:
      stdenv.mkDerivation {
        pname = "hotkey_manager_linux";
        inherit version src;
        inherit (src) passthru;

        _structuredAttrs = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall
          cp --recursive . "$out"
          runHook postInstall
        '';
      };
  };

  patches = [
    # drop libX11 dependency
    (fetchpatch {
      url = "https://github.com/appshubcc/Bettbox/commit/b6b86132f9851bf3970a05b50febd0bceb8e3ad8.patch";
      hash = "sha256-ZMZI9tvOcFdi3PhbBqlJNOY1jdi0gT9pw777FtdMfOM=";
      revert = true;
      excludes = [ "lib/common/tray.dart" ];
    })
  ];

  flutterBuildFlags = [ "--dart-define=APP_ENV=stable" ];

  nativeBuildInputs = [
    copyDesktopItems
    yq-go
    zip
  ];

  buildInputs = [
    keybinder3
    libayatana-appindicator
  ];

  preBuild = ''
    mkdir -p libclash/linux
    ln -s ${lib.getExe finalAttrs.passthru.core} libclash/linux/BettboxCore
  '';

  postInstall = ''
    install -Dm644 assets/images/icon.png $out/share/icons/hicolor/1024x1024/apps/bettbox.png

    mkdir -p $out/app/bettbox/data/flutter_assets/assets/data
    pushd $out/app/bettbox/data/flutter_assets/assets/data
    ln -s ${dbip-asn-lite.mmdb} ASN.mmdb
    ln -s ${v2ray-domain-list-community}/share/v2ray/geosite.dat geosite.dat
    popd

    pushd ${zashboard}
    zip -r -y $out/app/bettbox/data/flutter_assets/assets/data/zash.zip .
    popd
  '';

  extraWrapProgramArgs = [
    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    "$out/app/bettbox/lib"
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "bettbox";
      desktopName = "Bettbox";
      exec = "bettbox %U";
      terminal = false;
      type = "Application";
      icon = "bettbox";
      startupNotify = true;
      startupWMClass = "com.appshub.bettbox";
      comment = "Another Better Mihomo Client";
      categories = [ "Network" ];
      keywords = [
        "Bettbox"
        "Clash"
        "ClashMeta"
        "Mihomo"
        "Proxy"
      ];
    })
  ];

  passthru = {
    core = buildGoModule {
      pname = "bettbox-core";
      inherit (finalAttrs) version src;

      _structuredAttrs = true;
      vendorHash = "sha256-v65fgLt0zTZX2uix8c3l+12sXS1pRFZQ9pmRerg5igY=";
      modRoot = "core";
      env.CGO_ENABLED = 0;
      ldflags = [
        "-s"
        "-w"
      ];
      checkFlags = [
        "-skip"
        "TestActionResultJson/invalid_utf8"
      ];
      tags = [ "with_gvisor" ];
      subPackages = [ "." ];
      meta = finalAttrs.meta // {
        description = "Core for Bettbox";
        mainProgram = "core";
      };
    };
    code_forge-rust = rustPlatform.buildRustPackage {
      pname = "bettbox-code_forge-rust";
      inherit (finalAttrs) version src;

      _structuredAttrs = true;
      cargoRoot = "plugins/code_forge/rust";
      buildAndTestSubdir = "plugins/code_forge/rust";
      cargoHash = "sha256-wtjMQqBUjHejQtQsZbDX9LKzT9w/g0aYhMIc9/VBePY=";
      passthru.libraryPath = "lib/libcode_forge.so";
    };
    pubspecSource =
      runCommand "pubspec.lock.json"
        {
          inherit (finalAttrs) src patches;
          _structuredAttrs = true;
          nativeBuildInputs = [ yq-go ];
        }
        ''
          yq eval --output-format=json --prettyPrint $src/pubspec.lock > "$out"
        '';
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script {
        extraArgs = [
          "--subpackage"
          "core"
          "--subpackage"
          "code_forge-rust"
          "--use-github-releases"
        ];
      })
      (
        (_experimental-update-script-combinators.copyAttrOutputToFile "bettbox.pubspecSource" ./pubspec.lock.json)
        // {
          supportedFeatures = [ ];
        }
      )
    ];
  };

  meta = {
    description = "Another Better Mihomo Client, based on FlClash";
    homepage = "https://github.com/appshubcc/Bettbox";
    changelog = "https://github.com/appshubcc/Bettbox/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ chillcicada ];
    mainProgram = "Bettbox";
    platforms = lib.platforms.linux;
  };
})
