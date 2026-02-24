{
  lib,
  buildNpmPackage,
  cmake,
  dpkg,
  electron,
  fetchFromGitHub,
  fpm,
  icoutils,
  makeWrapper,
  nix-update-script,
  pngquant,
  udev,
}:

buildNpmPackage (finalAttrs: {
  pname = "eez-studio";
  version = "0.30.0";

  src = fetchFromGitHub {
    owner = "eez-open";
    repo = "studio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-61tbAYD/8NT1h3d4K9ZUWnsXMGjhdaDfi90i/02ko7k=";
  };

  npmDepsHash = "sha256-q1zJIJ97pAroUiewEySnqy0ytLT6KPMv+BytBr3HkEg=";

  __structuredAttrs = true;

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    npm_config_build_from_source = "true";
    USE_SYSTEM_FPM = "true";
  };

  npmFlags = [
    "--nodedir=${electron.headers}" # better-sqlite3 needs to be built against electron's ABI
  ];

  # pngquant-bin otherwise tries to download a prebuilt binary during npm rebuild.
  npmRebuildFlags = [ "--ignore-scripts" ];

  makeCacheWritable = true;

  nativeBuildInputs = [
    cmake
    dpkg
    fpm
    icoutils
    makeWrapper
  ];

  dontUseCmakeConfigure = true; # cmake is used to build a dependency

  buildInputs = [
    udev
  ];

  # npm prepares the Git dependency `lv_font_conv` in a shell that sources
  # `$stdenv/setup`, but structured attributes do not export `stdenv`.
  # TODO: remove once https://github.com/NixOS/nixpkgs/pull/547948 is merged.
  prePatch = ''
    export stdenv
  '';

  postPatch = ''
    # Workaround for https://github.com/electron/electron/issues/31121
    substituteInPlace packages/project-editor/eez-gui-lite/build.ts \
      --replace-fail 'process.resourcesPath!' "'$out/share/eez-studio/resources'"
    substituteInPlace packages/project-editor/lvgl/build.ts \
      --replace-fail 'process.resourcesPath!' "'$out/share/eez-studio/resources'"
    substituteInPlace packages/project-editor/lvgl/docker-build/build-manager.ts \
      --replace-fail 'process.resourcesPath' "'$out/share/eez-studio/resources'"
  '';

  preBuild = ''
    install -Dm755 ${lib.getExe pngquant} node_modules/pngquant-bin/vendor/pngquant
    npm rebuild ${lib.escapeShellArgs finalAttrs.npmFlags}
  '';

  # Build upstream's deb target so Electron Builder remains the source of truth
  # for the desktop entry, MIME types and icon layout extracted below.
  postBuild = ''
    npm exec electron-builder -- \
      --linux deb \
      --config.electronDist=${electron.dist} \
      --config.electronVersion=${electron.version} \
    ;
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/eez-studio $out/bin
    cp -r dist/*-unpacked/{locales,resources{,.pak}} $out/share/eez-studio

    makeWrapper ${lib.getExe electron} $out/bin/eez-studio \
      --add-flags $out/share/eez-studio/resources/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --inherit-argv0

    deb_root=$(mktemp -d)
    dpkg-deb --extract dist/*.deb "$deb_root"
    cp -r "$deb_root/usr/share/"{applications,icons,mime} $out/share

    substituteInPlace $out/share/applications/eezstudio.desktop \
      --replace-fail '/opt/EEZ Studio/eezstudio' "$out/bin/eez-studio"

    # The deb only has the 512x512 icon, so add the smaller sizes from icon.ico.
    icotool -x icon.ico
    for f in icon_*.png; do
      res=$(basename "$f" ".png" | cut -d"_" -f3 | cut -d"x" -f1-2)
      install -Dm644 "$f" "$out/share/icons/hicolor/$res/apps/eezstudio.png"
    done

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cross-platform low-code GUI and automation tool for embedded systems and T&M equipment";
    homepage = "https://www.envox.eu/studio/studio-introduction/";
    changelog = "https://github.com/eez-open/studio/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ ilkecan ];
    platforms = lib.platforms.linux;
    mainProgram = "eez-studio";
  };
})
