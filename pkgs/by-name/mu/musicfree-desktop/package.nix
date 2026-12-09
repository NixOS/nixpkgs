{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_11,
  pnpmConfigHook,
  makeDesktopItem,
  copyDesktopItems,
  makeWrapper,
  nix-update-script,
  electron,
  python3,
  nodejs,
  jq,
  gitMinimal,
  removeReferencesTo,
  xcodebuild,
  cctools,
  zip,
}:
let
  pnpm = pnpm_11;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "musicfree-desktop";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "maotoumao";
    repo = "MusicFreeDesktop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oJm1i4Htg1U8m/CKWkzJBWwwsCrQNaVq0H42x3K1n6U=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  patches = [
    # Use a local placeholder Electron archive. Fuses and signing apply to the
    # discarded executable, so disable them and use Nixpkgs' Electron at runtime.
    ./electron-packaging.patch
  ];

  postPatch = ''
    # The npm lockfile is obsolete; upstream builds with pnpm.
    rm package-lock.json

    # Electron's resourcesPath points to the shared Electron installation.
    substituteInPlace src/infra/globalContext/main.ts \
      --replace-fail "path.resolve(process.resourcesPath, 'res')" \
        "path.resolve(app.getAppPath(), '../res')"
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-t+aULr16SopOyjI2bYpbBA9TevMCRoyFqPdJ3CM0O0M=";
  };

  nativeBuildInputs = [
    nodejs
    jq
    pnpm
    pnpmConfigHook
    copyDesktopItems
    makeWrapper
    python3
    gitMinimal # Used by electron-forge
    zip
    removeReferencesTo
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcodebuild
    cctools.libtool # node-gyp invokes Apple's libtool with -static
  ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    # Forge expects a flat node_modules tree; pnpm 11 no longer reads .npmrc.
    pnpm_config_node_linker = "hoisted";
    # Build native modules against Electron rather than the build-time Node.js.
    npm_config_nodedir = electron.headers;
    # Prevent electron-forge's fancy UI from spamming the build logs.
    DEBUG = "electron-forge:*,electron-packager,@electron/get:*";
  };

  preBuild = ''
    # Override the version detected from the upstream Electron dependency.
    jq '.devDependencies.electron = "${electron.version}"' package.json > package.json.tmp
    mv package.json.tmp package.json

    # electron-packager only needs a placeholder executable and bundle metadata.
    electron_zip="$PWD/.electron-packager/electron-zips/electron-v${electron.version}-${stdenv.hostPlatform.node.platform}-${stdenv.hostPlatform.node.arch}.zip"
    mkdir -p "$(dirname "$electron_zip")"
    ${
      if stdenv.hostPlatform.isDarwin then
        ''
          for app in Electron.app{,/Contents/Frameworks/Electron\ Helper.app}; do
            mkdir -p "$app/Contents/MacOS"
            cp "${electron.dist}/$app/Contents/Info.plist" "$app/Contents/Info.plist"
            chmod +w "$app/Contents/Info.plist"
            echo dummy > "$app/Contents/MacOS/$(basename "$app" .app)"
          done
          zip -r "$electron_zip" Electron.app
          rm -r Electron.app
        ''
      else
        ''
          echo dummy > electron
          zip "$electron_zip" electron
          rm electron
        ''
    }
  '';

  buildPhase = ''
    runHook preBuild

    # better-sqlite3 makes its build a no-op when bundled prebuilds exist.
    # Remove them so Forge compiles the addon against our Electron headers.
    rm -r node_modules/better-sqlite3/prebuilds

    # Avoid pnpm reinstalling dependencies after the Electron version override.
    NODE_ENV=production node_modules/.bin/electron-forge package

    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "musicfree-desktop";
      desktopName = "MusicFree";
      exec = "MusicFree %U";
      icon = "musicfree-desktop";
      comment = finalAttrs.meta.description;
      categories = [
        "AudioVideo"
        "Audio"
        "Player"
      ];
      mimeTypes = [
        "x-scheme-handler/musicfree"
        "audio/mpeg"
        "audio/mp4"
        "audio/flac"
        "audio/x-flac"
        "audio/wav"
        "audio/x-wav"
        "audio/ogg"
        "audio/aac"
        "audio/x-ms-wma"
        "audio/x-ape"
        "audio/opus"
      ];
    })
  ];

  installPhase = ''
    runHook preInstall

    build_dir="out/MusicFree-${stdenv.hostPlatform.node.platform}-${stdenv.hostPlatform.node.arch}/${
      if stdenv.hostPlatform.isDarwin then "MusicFree.app/Contents/Resources" else "resources"
    }"
    app_dir="$out/share/musicfree-desktop"
    mkdir -p "$app_dir"
    cp -r "$build_dir"/{app.asar,app.asar.unpacked,res} "$app_dir/"
    find "$app_dir/app.asar.unpacked" -name '*.node' \
      -exec remove-references-to -t ${nodejs} '{}' \;

    makeWrapper ${lib.getExe electron} "$out/bin/MusicFree" \
      --add-flags "$app_dir/app.asar" \
      --set ELECTRON_FORCE_IS_PACKAGED 1 \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform=auto --enable-wayland-ime=true}}" \
      --inherit-argv0

    install -Dm644 "$app_dir/res/logo.png" "$out/share/icons/hicolor/512x512/apps/musicfree-desktop.png"

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p "$out/Applications/MusicFree.app/Contents/"{MacOS,Resources}
      cp "$build_dir/../Info.plist" "$out/Applications/MusicFree.app/Contents/"
      ln -s "$out/bin/MusicFree" "$out/Applications/MusicFree.app/Contents/MacOS/MusicFree"
      ln -s "$app_dir/res/logo.icns" "$out/Applications/MusicFree.app/Contents/Resources/electron.icns"
    ''}

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Customizable music player with plugin support";
    homepage = "https://musicfree.catcat.work";
    changelog = "https://github.com/maotoumao/MusicFreeDesktop/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    mainProgram = "MusicFree";
    platforms = electron.meta.platforms;
  };
})
