{
  lib,
  stdenv,
  copyDesktopItems,
  dart-sass,
  electron_43,
  fetchFromGitHub,
  fetchNpmDeps,
  libsecret,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  nodejs-slim_24,
  node-gyp,
  npmHooks,
  pkg-config,
}:

let
  electron = electron_43;
  nodejs = nodejs-slim_24;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "redisinsight";
  version = "3.12.0";

  src = fetchFromGitHub {
    owner = "redis";
    repo = "RedisInsight";
    tag = finalAttrs.version;
    hash = "sha256-Nf5tlVjyuPmAPms7HVKcklCgeDDtXSuEGF3lx82IJd0=";
  };

  npmDeps = fetchNpmDeps {
    name = "redisinsight-${finalAttrs.version}-base-offline-cache";
    inherit (finalAttrs) src;
    hash = "sha256-vsMjiwI3cxf5y+VPotGrv5/osUdTLa+VKmwLaemJFsE=";
  };

  innerOfflineCache = fetchNpmDeps {
    name = "redisinsight-${finalAttrs.version}-inner-offline-cache";
    inherit (finalAttrs) src;
    postPatch = "cd redisinsight";
    hash = "sha256-7odaUAKwfZ6c23qEYhP7uyJLci/eBNJZPONGFKP7lXU=";
  };

  apiOfflineCache = fetchNpmDeps {
    name = "redisinsight-${finalAttrs.version}-api-offline-cache";
    inherit (finalAttrs) src;
    postPatch = "cd redisinsight/api";
    hash = "sha256-/SHJg2+O02hm7IjyvxwjyHgBpT0bvV9kLU8wQGxkRQs=";
  };

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
    nodejs
    nodejs.npm
    (nodejs.python.withPackages (ps: [ ps.setuptools ]))
    node-gyp
    npmHooks.npmConfigHook
    pkg-config
  ];

  buildInputs = [
    libsecret # for `keytar` node module
  ];

  makeCacheWritable = true;

  postPatch = ''
    substituteInPlace redisinsight/api/config/default.ts \
      --replace-fail "process['resourcesPath']" "\"$out/share/redisinsight\""

    # has irrelevant files
    rm -r resources/app
  '';

  configurePhase = ''
    runHook preConfigure

    rm -r "$npm_config_cache"
    cd redisinsight
    npmDeps="$innerOfflineCache" npmConfigHook
    npm run postinstall

    rm -r node_modules/better-sqlite3/prebuilds
    (cd node_modules/better-sqlite3 && node-gyp rebuild)

    rm -r "$npm_config_cache"
    cd api
    npmDeps="$apiOfflineCache" npmConfigHook
    npm run postinstall
    cd ../..

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    # force the sass npm dependency to use our own sass binary instead of the bundled one
    substituteInPlace node_modules/sass/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'

    npm run --offline build:prod

    # TODO: Generate defaults. Currently broken because it requires network access.
    # yarn --offline --cwd=redisinsight/api build:defaults

    # Electron dist needs to be writable during the build.
    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    npm exec electron-builder -- \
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
