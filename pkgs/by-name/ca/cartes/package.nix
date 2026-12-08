{
  lib,
  stdenv,
  callPackage,
  fetchFromCodeberg,
  writableTmpDirAsHomeHook,
  nix-update-script,
  bun,
  makeWrapper,
  nodejs_26,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cartes";
  version = "3-unstable-2026-12-15";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromCodeberg {
    owner = "cartes";
    repo = "web";
    rev = "1372d1f27b1f0e21ff4edffdec3f9e2b9ebb564a";
    hash = "sha256-UthpZAdP3R2oJUKA3fhLCkhS8YXPObvC6cjZdRAFAHU=";
    postCheckout = ''
      pushd $out
      git log -1 --format=%cs > last-update-date.txt
      popd
    '';
  };

  patches = [
    # Building the transport sitemap needs a GTFS server, which the sandbox
    # cannot reach. The patch generates the sitemap at runtime instead. This
    # loses caching, and the patch handles fetch failures.
    ./transport-sitemap.patch

    # Upstream builds the public app URL from NEXT_PUBLIC_DOMAIN or its
    # deployment platform's host variables, and falls back to
    # http://localhost:8080 when none are set.
    #
    # The patch returns CARTES_PUBLIC_URL at runtime when set, or the browser
    # origin on the client, before that fallback.
    ./public-url.patch

    # Next prerenders the web manifest by default, which embeds the build-time
    # public URL in the output. The patch makes the manifest dynamic so each
    # request uses CARTES_PUBLIC_URL.
    ./manifest-dynamic.patch
  ];

  postPatch = ''
    substituteInPlace lib/writeBuildInfo.ts \
      --replace-fail \
        "execSync('git rev-parse --short HEAD').toString().trim()" \
        "'${finalAttrs.src.rev}'" \
      --replace-fail \
        "execSync('git log -1 --pretty=%B').toString().trim()" \
        "'Cartes ${finalAttrs.version}'"

    # Use pinned OsmAnd icons from ./osmand-icons instead of fetching them from
    # the cartes server, because that fetch is not reproducible.
    substituteInPlace app/icons/Icons.tsx \
      --replace-fail \
        'export const osmAndIconsUrlBase = `''${gtfsServerUrl}/osmand-icons/icons/svg/`' \
        "export const osmAndIconsUrlBase = '/osmand-icons/icons/svg/'"

    # The build requires this file. The `postinstall` script normally downloads
    # issues from the cartes repo to generate it. The sandbox has no network
    # access, so the patch writes an empty JSON array.
    echo '[]' > lib/issues.json

    # Upstream enables search engine indexing in production and hardcodes
    # `cartes.app` as the domain. The patch requires CARTES_INDEXNOW=1 to
    # enable indexing, so local instances are not indexed as `cartes.app`.
    substituteInPlace app/sitemap.ts \
      --replace-fail \
        "if (process.env.NODE_ENV === 'production') {" \
        "if (process.env.CARTES_INDEXNOW === '1') {"

    # The build and runtime both generate the same RSS feed. At runtime,
    # `writeFileSync` writes to the read-only Nix store (which fails),
    # and this patch catches that failure.
    substituteInPlace lib/rss.ts \
      --replace-fail \
        "writeFileSync('./.next/static/feed.xml', body)" \
        "try { writeFileSync('./.next/static/feed.xml', body) } catch {}"

    # Source maps are public and bloat the output. They also expose the
    # absolute build directory path `/build/source` in the store.
    substituteInPlace next.config.mjs \
      --replace-fail \
        "productionBrowserSourceMaps: true," \
        "productionBrowserSourceMaps: false,"
  '';

  nativeBuildInputs = [
    bun
    makeWrapper
    nodejs_26
  ];

  postConfigure = ''
    cp -r ${finalAttrs.passthru.bunDeps}/node_modules .
    patchShebangs node_modules

    # Patch next.js file-system-cache to use CARTES_CACHE_DIR
    substituteInPlace node_modules/next/dist/server/image-optimizer.js \
      --replace-fail \
        "this.cacheDir = (0, _path.join)(/* turbopackIgnore: true */ distDir, 'cache', 'images');" \
        "this.cacheDir = process.env.CARTES_CACHE_DIR ? _path.join(process.env.CARTES_CACHE_DIR, 'images') : (0, _path.join)(distDir, 'cache', 'images');"
    substituteInPlace node_modules/next/dist/server/lib/incremental-cache/file-system-cache.js \
      --replace-fail \
        "rootDir = _path.default.join(this.serverDistDir, '..', 'cache', 'fetch-cache');" \
        "rootDir = process.env.CARTES_CACHE_DIR ? _path.default.join(process.env.CARTES_CACHE_DIR, 'fetch-cache') : _path.default.join(this.serverDistDir, '..', 'cache', 'fetch-cache');"

    cp ${finalAttrs.passthru.osmand-icons}/osmAndIcons.json public/icons/osmAndIcons.json
    cp -r ${finalAttrs.passthru.osmand-icons}/osmand-icons public/osmand-icons
    chmod u+w public/osmand-icons
    cp last-update-date.txt public/osmand-icons/last-update-date.txt

    bun run pack-icons
    bun run add-panoramax-lib
    bun run update-maplibre-worker

    cp node_modules/browser-image-compression/dist/browser-image-compression.js \
      public/lib/browser-image-compression.js
  '';

  buildPhase = ''
    runHook preBuild

    bun run lib/writeBuildInfo.ts
    bun run copy-automerge-wasm
    bun run lingui:compile
    node node_modules/next/dist/bin/next build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/cartes
    cp -R . $out/lib/cartes/

    # The Turbopack build cache is about 260 MiB and runtime does not use it.
    # Next creates the cache directories it needs under CARTES_CACHE_DIR.
    rm -rf $out/lib/cartes/.next/cache

    mkdir -p $out/bin
    makeWrapper $out/lib/cartes/node_modules/.bin/next $out/bin/cartes \
      --add-flag start \
      --chdir $out/lib/cartes \
      --run 'cache="''${XDG_CACHE_HOME:-$HOME/.cache}/cartes"; mkdir -p "$cache"; export CARTES_CACHE_DIR="$cache"'

    runHook postInstall
  '';

  env = {
    NEXT_TELEMETRY_DISABLED = "1";
  };

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
        "--subpackage=bunDeps"
      ];
    };

    # The `postinstall` scripts normally produce these icons, but the `bunDeps`
    # FOD disables scripts because they're not reproducible.
    osmand-icons = callPackage ./osmand-icons { };

    # Adapted from: pkgs/by-name/de/degit/package.nix
    bunDeps = stdenv.mkDerivation {
      name = "${finalAttrs.pname}-bun-deps";
      inherit (finalAttrs) version src;

      __structuredAttrs = true;
      strictDeps = true;

      impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
        "GIT_PROXY_COMMAND"
        "SOCKS_SERVER"
      ];

      nativeBuildInputs = [
        bun
        writableTmpDirAsHomeHook
      ];

      dontConfigure = true;

      buildPhase = ''
        runHook preBuild

        export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
        # https://bun.com/docs/pm/cli/install#configuring-with-environment-variables

        # Bun always tries to use the fastest available installation method for
        # the target platform. On macOS, that’s clonefile and on Linux, that’s
        # hardlink.
        bun install \
          --backend=copyfile \
          --cpu="*" \
          --frozen-lockfile \
          --ignore-scripts \
          --no-progress \
          --os="*"

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p $out
        find . -type d -name node_modules -exec cp -R --parents {} $out \;

        runHook postInstall
      '';

      dontFixup = true;

      outputHash = "sha256-V2tIRDIRY8la8741Eo8DoZsD2Lw02DW2y1cvZP53/mo=";
      outputHashAlgo = "sha256";
      outputHashMode = "recursive";
    };
  };

  meta = {
    description = "Web mapping application with transit support";
    homepage = "https://cartes.app/";
    downloadPage = "https://codeberg.org/cartes/web";
    mainProgram = "cartes";
    license = lib.licenses.agpl3Plus;
    platforms = bun.meta.platforms;
    maintainers = [ ];
    teams = with lib.teams; [
      geospatial
      ngi
    ];
  };
})
