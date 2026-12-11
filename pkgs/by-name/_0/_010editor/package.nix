{
  lib,
  stdenv,
  fetchzip,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  makeWrapper,
  makeDesktopItem,
  cups,
  qt6,
  undmg,
  xkeyboard-config,
  writeScript,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "010editor";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "17.0.1";
=======
<<<<<<< HEAD
  version = "17.0.1";
=======
  version = "17.0.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "17.0.3";
=======
  version = "17.0.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = finalAttrs.passthru.srcs.${stdenv.hostPlatform.system};

  sourceRoot = ".";

  strictDeps = true;
  dontBuild = true;
  dontConfigure = true;

  nativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      autoPatchelfHook
      copyDesktopItems
      makeWrapper
      qt6.wrapQtAppsHook
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ undmg ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    cups
    qt6.qtbase
    qt6.qtwayland
    xkeyboard-config
  ];

  installPhase =
    let
      darwinInstall = ''
        mkdir -p $out/Applications
        cp -R *.app $out/Applications
      '';

      linuxInstall = ''
        mkdir -p $out/opt && cp -ar source/* $out/opt

        # Wrap binary: clean env, fix XKB lookup
        makeWrapper $out/opt/010editor $out/bin/010editor \
          --unset QT_PLUGIN_PATH \
          --set XKB_CONFIG_ROOT ${xkeyboard-config}/share/X11/xkb

        # Install icon
        install -D $out/opt/010_icon_128x128.png $out/share/icons/hicolor/128x128/apps/010.png
      '';
    in
    ''
      runHook preInstall
      ${if stdenv.hostPlatform.isDarwin then darwinInstall else linuxInstall}
      runHook postInstall
    '';

  desktopItems = [
    (makeDesktopItem {
      name = "010editor";
      exec = "010editor %f";
      icon = "010";
      desktopName = "010 Editor";
      genericName = "Text and hex editor";
      categories = [ "Development" ];
      mimeTypes = [
        "text/html"
        "text/plain"
        "text/x-c++hdr"
        "text/x-c++src"
        "text/xml"
      ];
    })
  ];

  passthru.srcs = {
    x86_64-linux = fetchzip {
      url = "https://download.sweetscape.com/010EditorLinux64Installer${finalAttrs.version}.tar.gz";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-eJvgw4+ItCYC4unu5C3khi4zrsKuOoEkS4oOCv6uU9w=";
=======
<<<<<<< HEAD
      hash = "sha256-eJvgw4+ItCYC4unu5C3khi4zrsKuOoEkS4oOCv6uU9w=";
=======
      hash = "sha256-mY8yBfmTDTXZ771wHvo9JDNVv/emxDa1zqJyOnHQwZo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-mY8yBfmTDTXZ771wHvo9JDNVv/emxDa1zqJyOnHQwZo=";
=======
      hash = "sha256-eJvgw4+ItCYC4unu5C3khi4zrsKuOoEkS4oOCv6uU9w=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    aarch64-darwin = fetchurl {
      url = "https://download.sweetscape.com/010EditorMacARM64Installer${finalAttrs.version}.dmg";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-YUTKyDpvTFq4GpOR8gdIBORyCYpoaSXeetIIW/R6fIo=";
=======
<<<<<<< HEAD
      hash = "sha256-YUTKyDpvTFq4GpOR8gdIBORyCYpoaSXeetIIW/R6fIo=";
=======
      hash = "sha256-LiRdqYGNUjt0BVz5VMvSkefFT806UE1Hb4XL+A8WOno=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-LiRdqYGNUjt0BVz5VMvSkefFT806UE1Hb4XL+A8WOno=";
=======
      hash = "sha256-YUTKyDpvTFq4GpOR8gdIBORyCYpoaSXeetIIW/R6fIo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  };

  passthru = {
    updateScript = writeScript "update-010editor" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl pcre2 common-updater-scripts

      set -eu -o pipefail

      # Expect the text in format of "Version: major.minor.patchlevel
      newVersion="$(curl -s https://sweetscape.com/download/010editor/ | pcre2grep -o1 'Version: ([0-9]+\.[0-9]+\.[0-9]+)' | sort -u)"
      for platform in ${toString finalAttrs.meta.platforms}; do
        update-source-version _010editor "$newVersion" --source-key=passthru.srcs.$platform --ignore-same-version
      done
    '';
  };

  meta = {
    description = "Text and hex editor";
    homepage = "https://www.sweetscape.com/010editor/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ eljamm ];
    platforms = [
      "aarch64-darwin"
      "x86_64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "010editor";
  };
})
