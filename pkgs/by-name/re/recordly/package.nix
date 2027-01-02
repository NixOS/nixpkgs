{
  lib,
  autoPatchelfHook,
  buildNpmPackage,
  copyDesktopItems,
  electron,
  ffmpeg-headless,
  fetchFromGitHub,
  gst_all_1,
  libx11,
  libxrandr,
  libxt,
  libxtst,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  pipewire,
  pkg-config,
  rustPlatform,
  stdenv,
}:
buildNpmPackage (finalAttrs: {
  pname = "recordly";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "webadderallorg";
    repo = "Recordly";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vrZTXPjAd6eARos+0BzjCj8kOawNBqpVv6uQvrGCg24=";
  };

  __structuredAttrs = true;

  npmDepsHash = "sha256-DBas9AnGMF7hQFx7onahIfBxVg2W6DmyR7VzXsGf31M=";

  # Running the asar through nixpkgs' electron leaves app.isPackaged false. Where
  # that decides between the packaged and the source layout, check for the asar
  # instead, so helpers run from app.asar.unpacked and wallpapers are found in
  # the assets electron-builder places next to it.
  postPatch = ''
    for file in electron/ipc/{paths/binaries,ffmpeg/binary,register/assets}.ts; do
      substituteInPlace $file \
        --replace-fail 'app.isPackaged' 'app.getAppPath().endsWith(".asar")'
    done
    substituteInPlace electron/ipc/project/manager.ts \
      --replace-fail 'path.join(app.getAppPath(), "public")' \
                     'path.join(path.dirname(app.getAppPath()), "assets")'
    # process.resourcesPath belongs to nixpkgs' electron, not to Recordly.
    substituteInPlace electron/main.ts \
      --replace-fail 'ensurePackagedRendererServer(RENDERER_DIST)' \
                     'ensurePackagedRendererServer(RENDERER_DIST, path.join(path.dirname(app.getAppPath()), "assets"))'

    # The pre-packaging hook vets and documents the FFmpeg and whisper.cpp
    # builds Recordly bundles in its own releases. We bundle neither and put
    # nixpkgs' ffmpeg on PATH, which the app prefers on Linux anyway.
    substituteInPlace electron-builder.json5 \
      --replace-fail '"beforePack": "./scripts/prepare-distribution-notices.mjs",' ""
  '';

  # uiohook-napi ships N-API prebuilts that autoPatchelfHook fixes up, and the
  # remaining install scripts only fetch sources for platforms we do not build.
  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
  ];

  buildInputs = [
    # for the sherpa-onnx speech recognition prebuilts
    stdenv.cc.cc.lib
    libx11
    libxrandr
    libxt
    libxtst
  ];

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  buildPhase = ''
    runHook preBuild

    npm exec tsc
    npm exec vite build
    node scripts/normalize-electron-main-cjs.mjs
    node scripts/smoke-electron-main-cjs.mjs

    # electron-builder flips the Electron fuses in place, so hand it a copy.
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    # The helper that records the screen through the desktop portal on Wayland.
    install -Dm755 ${lib.getExe finalAttrs.passthru.portal-cursor} \
      electron/native/bin/linux-${
        if stdenv.hostPlatform.isAarch64 then "arm64" else "x64"
      }/recordly-portal-cursor

    npm exec electron-builder -- \
      --dir \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron.version} \
      -c.npmRebuild=false

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/recordly
    cp -r release/linux*-unpacked/{locales,resources{,.pak}} $out/share/recordly

    makeWrapper ${lib.getExe electron} $out/bin/recordly \
      --add-flags $out/share/recordly/resources/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg-headless ]} \
      --set-default ELECTRON_IS_DEV 0 \
      --set-default RECORDLY_DISABLE_AUTO_UPDATES 1 \
      --inherit-argv0

    for size in 16 24 32 48 64 128 256 512 1024; do
      install -Dm644 icons/icons/png/''${size}x''${size}.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/recordly.png
    done

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "recordly";
      desktopName = "Recordly";
      comment = finalAttrs.meta.description;
      icon = "recordly";
      exec = "recordly %u";
      categories = [
        "AudioVideo"
        "Video"
        "Recorder"
      ];
      startupWMClass = "Recordly";
      terminal = false;
    })
  ];

  passthru = {
    portal-cursor = rustPlatform.buildRustPackage {
      pname = "recordly-portal-cursor";
      inherit (finalAttrs) version src;

      sourceRoot = "${finalAttrs.src.name}/electron/native/portal-cursor";

      cargoHash = "sha256-2UWsSdhs4aBvmC2AoF+sBNyShqF3fsL60h5YQfYANkw=";

      nativeBuildInputs = [
        makeWrapper
        pkg-config
        rustPlatform.bindgenHook
      ];

      buildInputs = [
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base
        # encoders and muxers the recordings are written with
        gst_all_1.gst-plugins-good
        gst_all_1.gst-plugins-bad
        gst_all_1.gst-plugins-ugly
        pipewire
      ];

      postFixup = ''
        wrapProgram $out/bin/recordly-portal-cursor \
          --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "$GST_PLUGIN_SYSTEM_PATH_1_0"
      '';

      meta.mainProgram = "recordly-portal-cursor";
    };

    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "portal-cursor"
      ];
    };
  };

  meta = {
    description = "Creator-focused screen recorder with auto-zoom, cursor effects, and backgrounds";
    longDescription = ''
      Creator-focused screen recorder with auto-zoom, cursor effects,
      backgrounds and annotations.

      Automatic captions are generated by whisper.cpp, which is not installed
      alongside Recordly. Install the whisper-cpp package to enable them, or
      point Recordly at a whisper-cli executable under Caption settings.

      Hiding the recording controls leaves Recordly running in the system
      tray, from where it is shown again or quit. GNOME displays tray icons
      only with the AppIndicator extension (gnomeExtensions.appindicator);
      without it, start Recordly again to bring the controls back.
    '';
    homepage = "https://recordly.dev";
    changelog = "https://github.com/webadderallorg/Recordly/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    mainProgram = "recordly";
    maintainers = with lib.maintainers; [ bittner ];
    platforms = lib.platforms.linux;
  };
})
