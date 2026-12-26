{
  lib,
  stdenv,
  copyDesktopItems,
  buildNpmPackage,
  electron,
  fetchFromGitLab,
  makeBinaryWrapper,
  makeDesktopItem,
  nix-update-script,
  systemdMinimal,
}:
buildNpmPackage (finalAttrs: {
  pname = "gridtracker2";
  version = "2.261224.1";

  src = fetchFromGitLab {
    owner = "gridtracker.org";
    repo = "gridtracker2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d/EgllmR4aZtgz7DbW18h7GOl1UbIx7p1I/AEQ5wgf0=";
  };

  npmDepsHash = "sha256-WTLF5DPIUtO1MupbA2ZHoC2ZcE99AyQNqSVshfMz/XA=";

  nativeBuildInputs = [
    makeBinaryWrapper
    copyDesktopItems
  ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = true;
    npm_config_build_from_source = "true";
  };

  makeCacheWritable = true;

  desktopItems = [
    (makeDesktopItem {
      name = "GridTracker2";
      desktopName = "GridTracker2";
      exec = "gridtracker2 %U";
      terminal = false;
      type = "Application";
      icon = "gridtracker2";
      startupWMClass = "GridTracker2";
      comment = "A warehouse of amateur radio information";
      categories = [
        "HamRadio"
        "Network"
      ];
    })
  ];

  buildPhase = ''
    runHook preBuild

    # Only ship the locally built serialport binding.
    rm -r node_modules/@serialport/bindings-cpp/prebuilds

    # the electronDist directory needs to be outside of the working directory
    # otherwise the electron-builder config accidentally includes it inside the .asar file
    electron_dist="$(mktemp -d)"
    cp -r ${electron.dist}/. "$electron_dist"
    chmod -R u+w "$electron_dist"

    npm exec electron-builder -- \
      --dir \
      -c.electronDist="$electron_dist" \
      -c.electronVersion=${electron.version} \
      -c.mac.identity=null
    # ^ disable codesigning on Darwin

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    mkdir -p "$out/share/gridtracker2"
    cp -r dist/linux*/{locales,resources} "$out/share/gridtracker2/"
    install -Dvm644 ./resources/icon.png \
      "$out/share/icons/hicolor/256x256/apps/gridtracker2.png"
    install -Dm644 build/linux/60-gridtracker2-streamdeck.rules -t "$out/lib/udev/rules.d"

    makeWrapper ${lib.getExe electron} $out/bin/gridtracker2 \
      --suffix PATH : ${lib.makeBinPath [ systemdMinimal ]} \
      --add-flags $out/share/gridtracker2/resources/app.asar \
      --add-flags "--no-sandbox --disable-gpu-sandbox" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --inherit-argv0
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications $out/bin
    cp -r dist/mac*/GridTracker2.app $out/Applications
    ln -s $out/Applications/GridTracker2.app/Contents/MacOS/GridTracker2 $out/bin/gridtracker2
  ''
  + ''
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Warehouse of amateur radio information";
    homepage = "https://gridtracker.org/";
    license = lib.licenses.bsd3;
    platforms = electron.meta.platforms;
    maintainers = with lib.maintainers; [ Cryolitia ];
    mainProgram = "gridtracker2";
  };
})
