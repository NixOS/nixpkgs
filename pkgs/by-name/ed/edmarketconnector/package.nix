{
  lib,
  fetchFromGitHub,
  stdenv,
  python3,
  makeWrapper,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:
let
  pythonEnv = python3.buildEnv.override {
    extraLibs = with python3.pkgs; [
      tkinter
      requests
      pillow
      (watchdog.overrideAttrs {
        disabledTests = [
          "test_select_fd" # Avoid `Too many open files` error. See https://github.com/gorakhargosh/watchdog/issues/1095
        ];
      })
      semantic-version
      psutil
      tomli-w
    ];
  };
in
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  rsync,
  curl,
  wmctrl,
  libxcb-cursor,
  libxkbcommon,
  xwininfo,
  xprop,
  xclip,
  wl-clipboard,
  extraPluginDependencies ? [ ],
}:
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
}:
let
  pythonEnv = python3.buildEnv.override {
    extraLibs = with python3.pkgs; [
      tkinter
      requests
      pillow
      (watchdog.overrideAttrs {
        disabledTests = [
          "test_select_fd" # Avoid `Too many open files` error. See https://github.com/gorakhargosh/watchdog/issues/1095
        ];
      })
      semantic-version
      psutil
      tomli-w
    ];
  };
in
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
stdenv.mkDerivation (finalAttrs: {
  pname = "edmarketconnector";
  version = "6.1.2";

  src = fetchFromGitHub {
    owner = "EDCD";
    repo = "EDMarketConnector";
    tag = "Release/${finalAttrs.version}";
    hash = "sha256-dnSzT1C4ElUkj34S3bYI+v0oKJQQ7zQBZ8OuhVB6ans=";
  };

  nativeBuildInputs = [ makeWrapper ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pythonEnv = python3.buildEnv.override {
    extraLibs = [
      python3.pkgs.tkinter
      python3.pkgs.requests
      python3.pkgs.pillow
      python3.pkgs.watchdog
      python3.pkgs.semantic-version
      python3.pkgs.psutil
      python3.pkgs.tomli-w

      # Plugin (from Plugin Browser) dependencies
      # EDMC-BioScan
      python3.pkgs.sqlalchemy

      # EDMCHotkeys
      python3.pkgs.python-xlib
      python3.pkgs.six
      # KeyD cant run via just the package, to use this plugin set "services.keyd.enable" to true in your NixOS config

      # EDMCModernOverlay
      rsync
      curl
      wmctrl
      libxcb-cursor
      libxkbcommon
      xwininfo
      xprop

      # EDMC_GalaxyGPS
      xclip
      wl-clipboard # If you are using wayland, you might need to set an env var as well, follow https://github.com/Fenris159/EDMC_GalaxyGPS#linux-users---clipboard-setup in that case.
    ]
    ++ extraPluginDependencies;
  };

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons/hicolor/512x512/apps/
    ln -s ${finalAttrs.src}/io.edcd.EDMarketConnector.png $out/share/icons/hicolor/512x512/apps/io.edcd.EDMarketConnector.png

    mkdir -p "$out/share/applications/"
    ln -s "${finalAttrs.src}/io.edcd.EDMarketConnector.desktop" "$out/share/applications/"

<<<<<<< HEAD
<<<<<<< HEAD
    makeWrapper ${pythonEnv}/bin/python $out/bin/edmarketconnector \
=======
<<<<<<< HEAD
    makeWrapper ${pythonEnv}/bin/python $out/bin/edmarketconnector \
=======
    makeWrapper ${finalAttrs.pythonEnv}/bin/python $out/bin/edmarketconnector \
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    makeWrapper ${finalAttrs.pythonEnv}/bin/python $out/bin/edmarketconnector \
=======
    makeWrapper ${pythonEnv}/bin/python $out/bin/edmarketconnector \
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      --add-flags "${finalAttrs.src}/EDMarketConnector.py"

    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/EDCD/EDMarketConnector";
    description = "Uploads Elite: Dangerous market data to popular trading tools";
    longDescription = "Downloads commodity market and other station data from the game Elite: Dangerous for use with all popular online and offline trading tools.";
    changelog = "https://github.com/EDCD/EDMarketConnector/releases/tag/Release%2F${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    mainProgram = "edmarketconnector";
    maintainers = with lib.maintainers; [
      jiriks74
      toasteruwu
    ];
  };
})
