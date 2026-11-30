{
  lib,
  stdenv,
  clang_20,
  fetchFromGitHub,
  buildNpmPackage,
  nix-update-script,
  electron,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  pkg-config,
  pixman,
  cairo,
  pango,
  npm-lockfile-fix,
  buildPackages,
}:

buildNpmPackage rec {
  pname = "bruno";
  version = "4.4.0";

  src = fetchFromGitHub {
    owner = "usebruno";
    repo = "bruno";
    tag = "v${version}";
    hash = "sha256-YiQbP2pfHf0djA8IYk9JKljK2RKwLwT2UGiBNJCR9po=";

    postFetch = ''
      ${lib.getExe npm-lockfile-fix} $out/package-lock.json
    '';
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-y7Kl3unEauDRTA6HH8e3PsuSFXqo3v/3lYT+z/D/n30=";
  npmFlags = [ "--legacy-peer-deps" ];

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin clang_20 # clang_21 breaks gyp builds
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    pixman
    cairo
    pango
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "bruno";
      desktopName = "Bruno";
      exec = "bruno %U";
      icon = "bruno";
      comment = "Opensource API Client for Exploring and Testing APIs";
      mimeTypes = [ "x-scheme-handler/bruno" ];
      categories = [ "Development" ];
      startupWMClass = "Bruno";
    })
  ];

  postPatch = ''
    substituteInPlace scripts/build-electron.sh \
      --replace-fail 'if [ "$1" == "snap" ]; then' 'exit 0; if [ "$1" == "snap" ]; then'

    # disable telemetry
    substituteInPlace packages/bruno-app/src/providers/App/index.js \
      --replace-fail "useTelemetry({ version });" ""

    # fix version reported in sidebar and about page
    ${lib.getExe buildPackages.jq} '.version |= "${version}"' packages/bruno-electron/package.json | ${lib.getExe' buildPackages.moreutils "sponge"} packages/bruno-electron/package.json
    ${lib.getExe buildPackages.jq} '.version |= "${version}"' packages/bruno-app/package.json | ${lib.getExe' buildPackages.moreutils "sponge"} packages/bruno-app/package.json

    # disable remote image download to prevent network calls to comply with build sandboxing
    substituteInPlace packages/bruno-app/plugins/remote-images/loader.cjs \
      --replace-fail 'const urls = findRemoteImageUrls(source, domains);' 'const urls = [];'

    # prevent 'prepare' from invoking tsx before patchShebangs fixes the interpreter
    ${lib.getExe buildPackages.jq} 'del(.scripts.prepare)' packages/bruno-sqlite/package.json | ${lib.getExe' buildPackages.moreutils "sponge"} packages/bruno-sqlite/package.json
  '';

  postConfigure = ''
    # patch shebangs for node_modules binaries (rollup, tsx) to prevent bad interpreter errors
    patchShebangs node_modules packages/*/node_modules
  '';

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = 1;

  npmRebuildFlags = [ "--ignore-scripts" ];

  buildPhase = ''
    runHook preBuild

    npm run build --workspace=packages/bruno-common
    npm run build --workspace=packages/bruno-graphql-docs
    npm run build --workspace=packages/bruno-schema-types
    npm run build --workspace=packages/bruno-converters
    npm run build --workspace=packages/bruno-app
    npm run build --workspace=packages/bruno-query
    npm run build --workspace=packages/bruno-filestore
    npm run build --workspace=packages/bruno-io
    npm run build --workspace=packages/bruno-requests
    npm run build --workspace=packages/bruno-sqlite

    npm run sandbox:bundle-libraries --workspace=packages/bruno-js

    bash scripts/build-electron.sh

    pushd packages/bruno-electron

    ${
      if stdenv.hostPlatform.isDarwin then
        ''
          cp -r ${electron.dist}/Electron.app ./
          find ./Electron.app -name 'Info.plist' | xargs -d '\n' chmod +rw

          substituteInPlace electron-builder-config.js \
            --replace-fail "identity: 'Anoop MD (W7LPPWA48L)'" 'identity: null' \
            --replace-fail "afterSign: 'notarize.js'," ""

          npm exec electron-builder -- \
            --dir \
            --config electron-builder-config.js \
            -c.electronDist=./ \
            -c.electronVersion=${electron.version} \
            -c.npmRebuild=false
        ''
      else
        ''
          npm exec electron-builder -- \
            --dir \
            -c.electronDist=${electron.dist} \
            -c.electronVersion=${electron.version} \
            -c.npmRebuild=false
        ''
    }

    popd

    runHook postBuild
  '';

  npmPackFlags = [ "--ignore-scripts" ];

  installPhase = ''
    runHook preInstall

    ${
      if stdenv.hostPlatform.isDarwin then
        ''
          mkdir -p $out/Applications

          cp -R packages/bruno-electron/out/**/Bruno.app $out/Applications/
        ''
      else
        ''
          mkdir -p $out/opt/bruno $out/bin

          cp -r packages/bruno-electron/dist/linux*-unpacked/{locales,resources{,.pak}} $out/opt/bruno

          makeWrapper ${lib.getExe electron} $out/bin/bruno \
            --add-flags $out/opt/bruno/resources/app.asar \
            --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
            --prefix LD_LIBRARY_PATH : ${
              lib.makeLibraryPath [
                stdenv.cc.cc.lib
              ]
            } \
            --set-default ELECTRON_IS_DEV 0 \
            --inherit-argv0

          for s in 16 32 48 64 128 256 512 1024; do
            size=${"$"}{s}x$s
            install -Dm644 $src/packages/bruno-electron/resources/icons/png/$size.png $out/share/icons/hicolor/$size/apps/bruno.png
          done
        ''
    }

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source IDE For exploring and testing APIs";
    homepage = "https://www.usebruno.com";
    license = lib.licenses.mit;
    mainProgram = "bruno";
    maintainers = with lib.maintainers; [
      gepbird
      kashw2
      mattpolzin
      water-sucks
      starsep
      samirbgno
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
