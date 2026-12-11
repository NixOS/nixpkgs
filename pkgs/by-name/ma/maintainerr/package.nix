{
  bashNonInteractive,
  cairo,
  coreutils,
  curl,
  fetchFromGitHub,
  findutils,
  giflib,
  gnused,
  lib,
  libjpeg,
  librsvg,
  makeWrapper,
  node-gyp,
  nodejs_26,
  pango,
  pixman,
  pkg-config,
  python3,
  runCommand,
  stdenv,
  vips,
  yarn-berry_4,
}:

let
  # Upstream requires node >= 26 (engines field in package.json)
  nodejs = nodejs_26;
  yarn-berry = yarn-berry_4.override { inherit nodejs; };
in
stdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  strictDeps = true;

  pname = "maintainerr";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.33.0";
=======
<<<<<<< HEAD
  version = "3.33.0";
=======
  version = "3.34.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.34.0";
=======
  version = "3.33.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Maintainerr";
    repo = "Maintainerr";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-1RY/o4V936cxZB96Vji5LA1pJOMrN3MOPRMdSWoPglc=";
=======
<<<<<<< HEAD
    hash = "sha256-1RY/o4V936cxZB96Vji5LA1pJOMrN3MOPRMdSWoPglc=";
=======
    hash = "sha256-SQFyk3Dg0cN0H2UK85igzOiFszUgpFsIDS47R/Fs+Uw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-SQFyk3Dg0cN0H2UK85igzOiFszUgpFsIDS47R/Fs+Uw=";
=======
    hash = "sha256-1RY/o4V936cxZB96Vji5LA1pJOMrN3MOPRMdSWoPglc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-dINkXMDVVm2M5vK4sozUBy2qN6Gq43zN/t2uOeUlPuc=";
=======
<<<<<<< HEAD
    hash = "sha256-dINkXMDVVm2M5vK4sozUBy2qN6Gq43zN/t2uOeUlPuc=";
=======
    hash = "sha256-Pcb2kfXUKsrq+615hVYpLF2w7Y66fOcQnVGRcQ/HSQg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Pcb2kfXUKsrq+615hVYpLF2w7Y66fOcQnVGRcQ/HSQg=";
=======
    hash = "sha256-dINkXMDVVm2M5vK4sozUBy2qN6Gq43zN/t2uOeUlPuc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs
    yarn-berry
    # Native modules must be built against the headers of the node that runs them
    (yarn-berry.yarnBerryConfigHook.override { inherit nodejs; })
    makeWrapper
    python3
    pkg-config
    node-gyp
  ];

  buildInputs = [
    # Lets patchShebangs resolve start.sh's /bin/sh
    bashNonInteractive
    cairo
    pango
    libjpeg
    giflib
    pixman
    librsvg
    vips
  ];

  env.SHARP_FORCE_GLOBAL_LIBVIPS = 1;

  disallowedReferences = [ python3 ];

  # Migrations are looked up at the Docker image's install path in production
  postPatch = ''
    substituteInPlace apps/server/src/app/config/typeOrmConfig.ts \
      --replace-fail "/opt/app/apps/server/dist/database/migrations" \
                     "$out/lib/maintainerr/apps/server/dist/database/migrations"
    substituteInPlace docker/start.sh \
      --replace-fail "/opt/app" "$out/lib/maintainerr"
  '';

  buildPhase = ''
    runHook preBuild

    # Upstream's Dockerfile builds the UI with this placeholder base path, which
    # docker/start.sh rewrites to $BASE_PATH in a copy of the UI on every start
    echo "VITE_BASE_PATH=/__PATH_PREFIX__" >> apps/ui/.env

    yarn turbo build
    yarn workspaces focus --all --production

    # Build better-sqlite3 and sharp from source instead of loading their
    # bundled prebuilt binaries. better-sqlite3 only compiles itself when no
    # prebuild matches the host, and sharp has no install script at all.
    rm -r node_modules/better-sqlite3/prebuilds node_modules/@img/sharp-*
    (cd node_modules/better-sqlite3 && node-gyp rebuild)
    (cd node_modules/sharp && node install/build.js)

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/maintainerr/apps/server $out/lib/maintainerr/packages/contracts

    cp -r node_modules $out/lib/maintainerr/

    cp -r apps/server/dist apps/server/package.json $out/lib/maintainerr/apps/server/
    cp -r apps/ui/dist $out/lib/maintainerr/apps/server/dist/ui
    cp -r apps/server/assets $out/lib/maintainerr/apps/server/dist/assets
    cp -r packages/contracts/dist packages/contracts/package.json $out/lib/maintainerr/packages/contracts/

    # Remove native build artifacts that bloat the closure. node-gyp is kept
    # as a production dependency by yarn but only needed for building, and its
    # patched shebangs would pull python into the closure.
    rm -r $out/lib/maintainerr/node_modules/{node-gyp,.bin/node-gyp}
    find $out/lib/maintainerr/node_modules \( \
      -name config.gypi \
      -o -name .deps \
      -o -name obj.target \
      -o -name '*Makefile' \
      -o -name '*.target.mk' \
      -o -name '*.a' \
      -o -name obj \
    \) -prune -exec rm -r {} +
    rm -r $out/lib/maintainerr/node_modules/better-sqlite3/{deps,build/deps,build/Release/test_extension.node}

    # Upstream's docker/start.sh stages the UI for BASE_PATH and sets
    # npm_package_version. The environment mirrors upstream's Dockerfile:
    # VERSION_TAG=latest is what release images set so the app reports its
    # package version, and io_uring is disabled as a workaround for
    # https://github.com/libuv/libuv/pull/4141
    install -Dm755 docker/start.sh $out/lib/maintainerr/start.sh
    makeWrapper $out/lib/maintainerr/start.sh $out/bin/maintainerr \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          findutils
          gnused
          nodejs
        ]
      } \
      --set NODE_ENV production \
      --set VERSION_TAG latest \
      --set UV_USE_IO_URING 0

    runHook postInstall
  '';

  passthru = {
    updateScript = ./update.sh;
    # alias for nix-update to be able to find and update this attribute
    inherit (finalAttrs) offlineCache;
    tests.simple =
      runCommand "maintainerr-test"
        {
          nativeBuildInputs = [
            finalAttrs.finalPackage
            curl
          ];
        }
        ''
          export DATA_DIR=$TMPDIR/data
          mkdir -p $DATA_DIR
          maintainerr &
          curl --fail --silent --show-error --retry 60 --retry-delay 1 --retry-connrefused \
            http://127.0.0.1:6246/api/health/ready
          curl --fail --silent --show-error http://127.0.0.1:6246/ | grep -q '<div id="root">'
          curl --fail --silent --show-error http://127.0.0.1:6246/api/app/status \
            | grep -q '"version":"${finalAttrs.version}"'
          kill %1
          touch $out
        '';
    tests.basePath =
      runCommand "maintainerr-test-base-path"
        {
          nativeBuildInputs = [
            finalAttrs.finalPackage
            curl
            gnused
          ];
        }
        ''
          export DATA_DIR=$TMPDIR/data BASE_PATH=/maintainerr
          mkdir -p $DATA_DIR
          maintainerr &
          curl --fail --silent --show-error --retry 60 --retry-delay 1 --retry-connrefused \
            http://127.0.0.1:6246/maintainerr/api/health/ready
          asset=$(curl --fail --silent --show-error http://127.0.0.1:6246/maintainerr/ \
            | sed -n 's|.*src="\(/maintainerr/assets/[^"]*\)".*|\1|p' | head -n1)
          [ -n "$asset" ]
          curl --fail --silent --show-error --output /dev/null "http://127.0.0.1:6246$asset"
          kill %1
          touch $out
        '';
  };

  meta = {
    description = "Rules-based media library maintenance tool for Plex/Jellyfin";
    homepage = "https://github.com/Maintainerr/Maintainerr";
    changelog = "https://github.com/Maintainerr/Maintainerr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kiriwalawren ];
    mainProgram = "maintainerr";
    platforms = lib.platforms.linux;
  };
})
