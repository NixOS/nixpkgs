{
  lib,
  stdenv,
  buildNpmPackage,
  copyDesktopItems,
  darwin,
  electron_44,
  fetchFromGitHub,
  libicns,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  nodejs_24,
  xdg-utils,
}:

buildNpmPackage (finalAttrs: {
  pname = "responsively-app";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "responsively-org";
    repo = "responsively-app";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T7znVUhrfh7gRHnOSHG/yAQoAnMo9+C19U1zaRk+mFU=";
  };

  sourceRoot = "source/desktop-app";
  nodejs = nodejs_24;
  npmDepsHash = "sha256-4XYKrxvRUDjh8a0l1iJsm0eUk34QOVoAP7VMmQfX2XY=";
  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ copyDesktopItems ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
    libicns
  ];

  postPatch = ''
    # Load tsx without starting the CLI's IPC server for this one-shot script.
    substituteInPlace package.json \
      --replace-fail '&& tsx ./.erb/scripts/generate-mcp-manifest.ts' '&& node --import tsx ./.erb/scripts/generate-mcp-manifest.ts'

    # Updates are managed by Nix, including launches from Finder.
    substituteInPlace src/main/main.ts \
      --replace-fail 'new AppUpdater()' 'new AppUpdater(false)'
    substituteInPlace src/main/app-updater.ts \
      --replace-fail 'constructor() {' 'constructor(checkForUpdates = true) {' \
      --replace-fail 'if (process.env.CI ||' 'if (!checkForUpdates || process.env.CI ||'
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    # Linux uses the shared Electron executable with resources in this package.
    substituteInPlace src/main/main.ts src/main/mcp/beacon.ts \
      --replace-fail 'process.resourcesPath' 'path.dirname(app.getAppPath())'
    # The MCP bridge already has a persistent path in the Nix store.
    substituteInPlace src/main/mcp/beacon.ts \
      --replace-fail 'process.env.APPIMAGE ?? process.execPath' 'process.env.RESPONSIVELY_APP_EXECUTABLE ?? process.execPath' \
      --replace-fail "if (process.platform !== 'linux')" "if (process.platform !== 'linux' || process.env.RESPONSIVELY_APP_EXECUTABLE)"
  '';

  buildPhase = ''
    runHook preBuild

    npm run build:main
    npm run build:renderer
    npm run build:mcp

    runHook postBuild
  '';

  postBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    cp -R ${electron_44.dist} electron-dist
    chmod -R u+w electron-dist
    cp -R ${finalAttrs.passthru.browserSyncModules}/node_modules release/app/

    png2icns responsivelyapp.icns assets/icons/{16x16,32x32,128x128,256x256,512x512}.png
    npm pkg set 'build.mac.protocols[0].name=ResponsivelyApp' \
      'build.mac.protocols[0].schemes[0]=responsively'
    npm pkg delete build.afterSign

    npm exec -- electron-builder --mac --arm64 --dir --publish never \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron_44.version} \
      -c.npmRebuild=false \
      -c.mac.icon=responsivelyapp.icns \
      -c.mac.identity=null
  '';

  # Webpack leaves BrowserSync external and upstream locks it separately.
  passthru.browserSyncModules = buildNpmPackage {
    pname = "${finalAttrs.pname}-browser-sync";
    inherit (finalAttrs)
      src
      version
      nodejs
      npmRebuildFlags
      ;
    sourceRoot = "source/desktop-app/release/app";
    npmDepsHash = "sha256-eBQBoiU5Xajc8d/M5FfA5zUQuDuXcEUu3jPPxJRFCtI=";
    dontNpmBuild = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      mv node_modules "$out/"
      runHook postInstall
    '';
  };

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--subpackage=browserSyncModules"
    ];
  };

  installPhase = ''
    runHook preInstall

    install -Dm644 ../LICENSE "$out/share/doc/${finalAttrs.pname}/LICENSE"
    install -Dm644 LICENSE "$out/share/doc/${finalAttrs.pname}/LICENSE.electron-react-boilerplate"
    install -Dm644 src/renderer/components/Previewer/Device/frames/NOTICE.md \
      "$out/share/doc/${finalAttrs.pname}/device-frames-NOTICE.md"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    resources="$out/share/${finalAttrs.pname}"
    app="$resources/app"
    mkdir -p "$app/dist"
    cp release/app/package.json "$app/"
    cp -r release/app/dist/{main,renderer} "$app/dist/"
    cp -r assets release/app/dist/mcp "$resources/"
    ln -s ${finalAttrs.passthru.browserSyncModules}/node_modules "$app/"

    for icon in assets/icons/*.png; do
      size="$(basename "$icon" .png)"
      install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/responsivelyapp.png"
    done

    makeWrapper ${lib.getExe electron_44} "$out/bin/${finalAttrs.pname}" \
      --add-flags "$app" \
      --set CHROME_DESKTOP responsivelyapp.desktop \
      --set ELECTRON_FORCE_IS_PACKAGED 1 \
      --set RESPONSIVELY_APP_EXECUTABLE "$out/bin/${finalAttrs.pname}" \
      --prefix PATH : ${lib.makeBinPath [ xdg-utils ]}
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p "$out/Applications"
    mv release/build/mac-arm64/ResponsivelyApp.app "$out/Applications/"
    makeWrapper "$out/Applications/ResponsivelyApp.app/Contents/MacOS/ResponsivelyApp" \
      "$out/bin/${finalAttrs.pname}"
  ''
  + ''

    runHook postInstall
  '';

  desktopItems = lib.optionals stdenv.hostPlatform.isLinux [
    (makeDesktopItem {
      name = "responsivelyapp";
      desktopName = "ResponsivelyApp";
      comment = finalAttrs.meta.description;
      exec = "${finalAttrs.pname} %U";
      icon = "responsivelyapp";
      startupWMClass = "ResponsivelyApp";
      categories = [ "Development" ];
      mimeTypes = [ "x-scheme-handler/responsively" ];
    })
  ];

  meta = {
    description = "Modified web browser that helps in responsive web development";
    homepage = "https://responsively.app/";
    changelog = "https://github.com/responsively-org/responsively-app/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ schembriaiden ];
    mainProgram = "responsively-app";
    mainDarwinApp = "ResponsivelyApp.app";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
