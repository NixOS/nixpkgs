{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  asar,
  autoPatchelfHook,
  bashInteractive,
  imagemagick,
  makeShellWrapper,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-core,
  bubblewrap,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libGL,
  libayatana-appindicator,
  libgbm,
  libnotify,
  libpulseaudio,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxcrypt-legacy,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxscrnsaver,
  libxtst,
  nspr,
  nss,
  pango,
  systemdLibs,
  vulkan-loader,
  xdg-user-dirs,
  xdg-utils,
  zlib,
  writeShellApplication,
  writeShellScript,
  curl,
  yq-go,
  common-updater-scripts,
  testers,
  commandLineArgs ? "",
}:

let
  # Minimal desktops may not initialize user-dirs.dirs. Respect existing
  # configurations, including an explicitly disabled Documents directory.
  # Remove this helper and the workspace controller patch once the packaged release
  # includes a fix for https://github.com/deepseek-ai/deepseek-harness/discussions/16218
  documentsDirectory = writeShellScript "dsh-documents-directory" ''
    if [[ -f "''${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs" ]]; then
      directory="$(${lib.getExe' xdg-user-dirs "xdg-user-dir"} DOCUMENTS)" || exit 1
      # A disabled directory resolves to $HOME/ with a trailing slash, which
      # defeats the controller's string comparison. Report it as unavailable.
      if [[ "$directory" -ef "$HOME" ]]; then
        exit 0
      fi
    else
      directory="$HOME/Documents"
    fi
    printf '%s\n' "$directory"
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "deepseek-harness-desktop";
  version = "0.4.0-rc.2";

  src = fetchurl {
    url = "https://download.deepseek.com/dsh-desk/bin/linux-x64/stable/deepseek-harness-${finalAttrs.version}-linux-x86_64.AppImage";
    hash = "sha256-Er1cYKOTscvg/KoqOc4Y5KwKgs4FJLM3SPtmLuBki0s=";
  };

  appimageContents = appimageTools.extract {
    inherit (finalAttrs) pname version src;
  };

  strictDeps = true;
  __structuredAttrs = true;
  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;
  dontAutoPatchelf = true;

  nativeBuildInputs = [
    asar
    autoPatchelfHook
    imagemagick
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libgbm
    libx11
    libxcb
    libxcomposite
    libxcrypt-legacy
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemdLibs
    zlib
  ];

  runtimeDependencies = map lib.getLib [
    libGL
    libayatana-appindicator
    libnotify
    libpulseaudio
    libsecret
    libxscrnsaver
    libxtst
    stdenv.cc.cc.lib
    systemdLibs
    vulkan-loader
  ];

  autoPatchelfIgnoreMissingDeps = [
    # Bundled musl variants of koffi and @deepseek-ai/node-addon-system are unused on glibc systems.
    "libc.musl-x86_64.so.1"
    "libc.so"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/deepseek-harness-desktop $out/bin

    cp -r ${finalAttrs.appimageContents}/. $out/lib/deepseek-harness-desktop/
    chmod -R u+w $out/lib/deepseek-harness-desktop

    # The persistent PTY shell fails to start on NixOS because it defaults to /bin/bash.
    # Remove when https://github.com/deepseek-ai/deepseek-harness/discussions/1913 solved.
    archive=$out/lib/deepseek-harness-desktop/resources/app.asar
    asar extract "$archive" app
    substituteInPlace app/dsh/node_modules/@deepseek-ai/dsh-terminal-bash/lib/index.js \
      --replace-fail 'const DEFAULT_BASH_SHELL = "/bin/bash";' \
        'const DEFAULT_BASH_SHELL = "${lib.getExe bashInteractive}";'

    substituteInPlace app/dsh/node_modules/@deepseek-ai/dsh-api-workspace-controller/lib/index.js \
      --replace-fail 'run("xdg-user-dir", ["DOCUMENTS"]' 'run("${documentsDirectory}", []'

    # Preserve executable bits lost across asar extract/pack.
    while IFS= read -r -d "" file; do
      chmod +x "app/$file"
    done < <(cd "${finalAttrs.appimageContents}/resources/app.asar.unpacked" && find . -type f -perm /111 -print0)

    # Keep unpacked packages and native binaries accessible outside the ASAR.
    unpackedDirs=$(
      cd "$archive.unpacked"
      find dsh -type d -exec test -f '{}/package.json' \; -print -prune | sort | paste -sd,
    )
    rm -rf "$archive" "$archive.unpacked"
    unpackDirArg=()
    if [[ -n "$unpackedDirs" ]]; then
      if [[ "$unpackedDirs" == *,* ]]; then
        unpackDirArg=(--unpack-dir "{$unpackedDirs}")
      else
        unpackDirArg=(--unpack-dir "$unpackedDirs")
      fi
    fi
    asar pack app "$archive" \
      "''${unpackDirArg[@]}" \
      --unpack '{*.node,*.so,*.so.*,rg,landlock-run}'

    # Remove AppImage-specific wrappers, bundled legacy libs, and auto-updater config.
    # Absent resources/app-update.yml cleanly disables the built-in electron-updater.
    rm -rf \
      $out/lib/deepseek-harness-desktop/AppRun \
      $out/lib/deepseek-harness-desktop/deepseek-harness.desktop \
      $out/lib/deepseek-harness-desktop/deepseek-harness.png \
      $out/lib/deepseek-harness-desktop/.DirIcon \
      $out/lib/deepseek-harness-desktop/usr \
      $out/lib/deepseek-harness-desktop/resources/app-update.yml

    install -Dm644 ${finalAttrs.appimageContents}/deepseek-harness.desktop \
      $out/share/applications/deepseek-harness.desktop
    substituteInPlace $out/share/applications/deepseek-harness.desktop \
      --replace-fail "Exec=AppRun %U" "Exec=deepseek-harness-desktop %U"
    sed -i '/^X-AppImage-Version=/d' $out/share/applications/deepseek-harness.desktop

    iconSrc="${finalAttrs.appimageContents}/usr/share/icons/hicolor/1024x1024/apps/deepseek-harness.png"
    install -Dm644 "$iconSrc" \
      $out/share/icons/hicolor/1024x1024/apps/deepseek-harness.png
    for size in 16 24 32 48 64 128 256 512; do
      mkdir -p $out/share/icons/hicolor/''${size}x''${size}/apps
      magick "$iconSrc" -resize ''${size}x''${size} \
        $out/share/icons/hicolor/''${size}x''${size}/apps/deepseek-harness.png
    done

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath $out/lib/deepseek-harness-desktop
    addAutoPatchelfSearchPath $out/lib/deepseek-harness-desktop/resources/runtime/primary-runtime/dependencies/python/lib
    addAutoPatchelfSearchPath $out/lib/deepseek-harness-desktop/resources/runtime/primary-runtime/dependencies/python/lib/python3.12/site-packages/numpy.libs
    addAutoPatchelfSearchPath $out/lib/deepseek-harness-desktop/resources/runtime/primary-runtime/dependencies/python/lib/python3.12/site-packages/pillow.libs

    makeShellWrapper $out/lib/deepseek-harness-desktop/deepseek-harness $out/bin/deepseek-harness-desktop \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : ${
        lib.makeBinPath [
          bubblewrap
          xdg-utils
        ]
      } \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true --wayland-text-input-version=3}}" \
      ${lib.optionalString (commandLineArgs != "") "--add-flags ${lib.escapeShellArg commandLineArgs}"}
  '';

  postFixup = ''
    autoPatchelf -- "$out"

    # patchelf corrupts the prebuilt sharp libvips-cpp shared library's ELF layout,
    # causing segfaults on dlopen. Restore the untouched library after autoPatchelf
    # has resolved sharp.node's RPATH; libstdc++/libgcc are loaded via sharp.node and
    # the host process runtimeDependencies.
    cp -af \
      ${finalAttrs.appimageContents}/resources/app.asar.unpacked/dsh/node_modules/sharp/linux-x64/sharp/src/build/Release/libvips-cpp.so* \
      $out/lib/deepseek-harness-desktop/resources/app.asar.unpacked/dsh/node_modules/sharp/linux-x64/sharp/src/build/Release/
  '';

  passthru = {
    updateScript = lib.getExe (writeShellApplication {
      name = "update-deepseek-harness-desktop";
      runtimeInputs = [
        curl
        yq-go
        common-updater-scripts
      ];
      text = ''
        feed="$(curl -fsSL https://download.deepseek.com/dsh-desk/feeds/linux-x64/stable-linux.yml)"
        version="$(yq -e '.["version"]' - <<< "$feed")"
        update-source-version deepseek-harness-desktop "$version"
      '';
    });
    tests.cli-version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "HOME=$TMPDIR ${finalAttrs.finalPackage}/lib/deepseek-harness-desktop/resources/runtime/cli/bin/dsh --version";
    };
  };

  meta = {
    description = "Official desktop AI agent harness application of Deepseek";
    longDescription = ''
      DeepSeek Harness Desktop is the official Electron desktop application for
      DeepSeek Harness (dsh), bundling the dsh runtime, web workspace UI, and
      supporting runtimes in a native desktop shell.
    '';
    homepage = "https://github.com/deepseek-ai/deepseek-harness";
    downloadPage = "https://www.deepseek.com/harness/";
    changelog = "https://github.com/deepseek-ai/deepseek-harness/releases/tag/dsh-v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "deepseek-harness-desktop";
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [ Sha1rholder ];
  };
})
