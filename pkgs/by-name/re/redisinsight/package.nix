{
  lib,
  stdenv,

  fetchFromGitHub,
  fetchYarnDeps,
  makeDesktopItem,
  nix-update-script,

  copyDesktopItems,
  dart-sass,
  makeWrapper,
  nodejs-slim_24,
  pkg-config,
  yarnConfigHook,

  electron_41,
  libsecret,
  sqlite,
}:

let
  electron = electron_41;
  nodejs = nodejs-slim_24;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "redisinsight";
  version = "3.6.0";

  src = fetchFromGitHub {
    owner = "redis";
    repo = "RedisInsight";
    rev = finalAttrs.version;
    hash = "sha256-YnBy++KshDVNw3p1gf7gHydQyyh03fkSULhnZsqZMxs=";
  };

  patches = [
    # the `file:` specifier doesn't seem to be supported with fetchYarnDeps
    # upstream uses it to point the cpu-features dependency to a stub package
    # so it's safe to remove
    ./remove-cpu-features.patch
  ];

  baseOfflineCache = fetchYarnDeps {
    name = "redisinsight-${finalAttrs.version}-base-offline-cache";
    inherit (finalAttrs) src patches;
    hash = "sha256-lfCasq3C0jD4wNpguxSOxwrR0Sx3ZfwK95Ib31TShSQ=";
  };

  innerOfflineCache = fetchYarnDeps {
    name = "redisinsight-${finalAttrs.version}-inner-offline-cache";
    inherit (finalAttrs) src patches;
    postPatch = "cd redisinsight";
    hash = "sha256-vdBSquVsIeMh5eZMRxYdVz3iuhM27RgEtI6FZqjCP74=";
  };

  apiOfflineCache = fetchYarnDeps {
    name = "redisinsight-${finalAttrs.version}-api-offline-cache";
    inherit (finalAttrs) src patches;
    postPatch = "cd redisinsight/api";
    hash = "sha256-8u4igcegknwydNsVLcPv6E5/uwQJpwNWhIpCujfoXqk=";
  };

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
    nodejs
    nodejs.npm
    (nodejs.python.withPackages (ps: [ ps.setuptools ]))
    pkg-config
    yarnConfigHook
  ];

  buildInputs = [
    sqlite # for `sqlite3` node module
    libsecret # for `keytar` node module
  ];

  postPatch = ''
    substituteInPlace redisinsight/api/config/default.ts \
      --replace-fail "process['resourcesPath']" "\"$out/share/redisinsight\""

    # has irrelevant files
    rm -r resources/app
  '';

  # will run yarnConfigHook manually later
  dontYarnInstallDeps = true;

  configurePhase = ''
    runHook preConfigure

    yarnOfflineCache="$baseOfflineCache" yarnConfigHook
    cd redisinsight
    yarnOfflineCache="$innerOfflineCache" yarnConfigHook
    cd api
    yarnOfflineCache="$apiOfflineCache" yarnConfigHook
    cd ../..

    export npm_config_nodedir=${electron.headers}
    export npm_config_sqlite=${lib.getDev sqlite}
    export ELECTRON_SKIP_BINARY_DOWNLOAD=1
    npm rebuild --verbose --no-progress
    cd redisinsight
    npm rebuild --verbose --no-progress
    export npm_config_nodedir=${nodejs}
    cd api
    npm rebuild --verbose --no-progress
    cd ../..

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    # force the sass npm dependency to use our own sass binary instead of the bundled one
    substituteInPlace node_modules/sass/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'

    yarn --cwd redisinsight/api generate:api-client
    yarn --offline build:prod

    # TODO: Generate defaults. Currently broken because it requires network access.
    # yarn --offline --cwd=redisinsight/api build:defaults

    # Electron dist needs to be writable during the build.
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    yarn --offline electron-builder \
      --dir \
      -c.electronDist=electron-dist \
      -c.electronVersion=${electron.version} \
      -c.npmRebuild=false # we've already rebuilt the native libs using the electron headers

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/redisinsight"/{app,defaults,static/plugins,static/resources/plugins}

    cp -r release/*-unpacked/{locales,resources{,.pak}} "$out/share/redisinsight/app"
    mv "$out/share/redisinsight/app/resources/resources" "$out/share/redisinsight"

    # icons
    for icon in "$out/share/redisinsight/resources/icons"/*.png; do
      mkdir -p "$out/share/icons/hicolor/$(basename $icon .png)/apps"
      ln -s "$icon" "$out/share/icons/hicolor/$(basename $icon .png)/apps/redisinsight.png"
    done

    makeWrapper '${electron}/bin/electron' "$out/bin/redisinsight" \
      --add-flags "$out/share/redisinsight/app/resources/app.asar" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
      --inherit-argv0

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "redisinsight";
      exec = "redisinsight %u";
      icon = "redisinsight";
      desktopName = "RedisInsight";
      genericName = "RedisInsight Redis Client";
      comment = finalAttrs.meta.description;
      categories = [ "Development" ];
      startupWMClass = "redisinsight";
    })
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--custom-dep"
      "baseOfflineCache"
      "--custom-dep"
      "innerOfflineCache"
      "--custom-dep"
      "apiOfflineCache"
    ];
  };

  meta = {
    description = "Developer GUI for Redis";
    downloadPage = "https://github.com/redis/RedisInsight";
    homepage = "https://redis.io/insight";
    license = lib.licenses.sspl;
    maintainers = with lib.maintainers; [
      tomasajt
    ];
    platforms = lib.platforms.linux;
    teams = [ lib.teams.redis ];
  };
})
