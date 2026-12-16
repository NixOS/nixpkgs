{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  autoPatchelfHook,
  python3,
  makeWrapper,
  nix-update-script,
  nixosTests,
}:

buildNpmPackage (finalAttrs: {
  pname = "trek";
  version = "5.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "liketrek";
    repo = "TREK";
    tag = "v${finalAttrs.version}";
    hash = "sha256-v738Jcs3QPdHDzj3rUif1qvOQhgFormIgZJ971TsjBM=";
  };

  npmDepsHash = "sha256-/7wAykDQVhV3af6Ua8SngkY6MI8kHLjdVwwotGUMaUw=";

  nodejs = nodejs_24;

  nativeBuildInputs = [
    makeWrapper
    autoPatchelfHook
    python3
  ];

  buildInputs = [ stdenv.cc.cc.lib ];

  # The install script of plyr, a client dependency, needs network access.
  npmRebuildFlags = [ "--ignore-scripts" ];

  # The data and uploads symlinks point at the state directory, which only exists at runtime.
  dontCheckForBrokenSymlinks = true;

  buildPhase = ''
    runHook preBuild

    patchShebangs {client,server,shared}/node_modules

    npm run build --workspace=shared
    npm run build --workspace=server
    npm run build --workspace=client

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    app=$out/share/trek
    mkdir -p $app/server

    npm ci --workspace=server --omit=dev --ignore-scripts

    # Musl builds and Bare-runtime addons can never be loaded by Node on glibc.
    rm -rf node_modules/@*/*-musl node_modules/bare-*/prebuilds

    pushd node_modules/better-sqlite3
    rm -rf prebuilds
    npm run build-release --offline
    find build -mindepth 1 -not -path build/Release -not -path build/Release/better_sqlite3.node -delete
    popd

    cp -a node_modules $app/node_modules
    cp package.json $app/

    mkdir -p $app/shared
    cp -a shared/dist $app/shared/dist
    cp shared/package.json $app/shared/

    cp -a server/node_modules server/dist server/assets $app/server/
    cp server/package.json server/tsconfig.json $app/server/

    mkdir -p $app/server/scripts
    cp server/scripts/migrate-encryption.ts server/scripts/migrate-encryption-stores.ts $app/server/scripts/
    cp server/reset-admin.js $app/server/

    cp -a client/dist $app/server/public
    cp -a client/public/fonts $app/server/public/fonts

    cp -a wiki $app/wiki

    ln -s ../../data $app/server/data
    ln -s ../../uploads $app/server/uploads

    makeWrapper ${lib.getExe finalAttrs.nodejs} $out/bin/trek \
      --add-flags "--require tsconfig-paths/register" \
      --add-flags "dist/index.js"

    runHook postInstall
  '';

  passthru = {
    tests = { inherit (nixosTests) trek; };
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^v([0-9.]+)$"
      ];
    };
  };

  meta = {
    description = "Self-hosted collaborative travel and trip planner";
    longDescription = "A self-hosted travel/trip planner with real-time collaboration, interactive maps, PWA support, SSO, budgets, packing lists, and more.";
    homepage = "https://liketrek.com";
    downloadPage = "https://github.com/liketrek/TREK";
    changelog = "https://github.com/liketrek/TREK/releases/tag/v${finalAttrs.version}";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
    license = lib.licenses.agpl3Only;
    mainProgram = "trek";
    maintainers = with lib.maintainers; [ charludo ];
    platforms = lib.platforms.linux;
  };
})
