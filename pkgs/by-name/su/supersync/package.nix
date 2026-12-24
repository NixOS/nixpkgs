{
  lib,
  buildNpmPackage,
  fetchgit,
  fetchNpmDeps,
  makeWrapper,
  nodejs_24,
  jq,
  runtimeShell,
  callPackage,
}:
let
  version = "20.4.0";
  rev = "a675fd10994a5ebf259a026057a16590a153a584";

  # Upstream pins @prisma/client and the Prisma CLI at 5.22.0. Nixpkgs only
  # carries source-built 6.x/7.x engines, so keep the matching 5.22 engines
  # built from source alongside this package.
  prismaEngines = callPackage ./prisma-engines.nix { };

  src = fetchgit {
    url = "https://github.com/super-productivity/super-productivity.git";
    inherit rev;
    hash = "sha256-5pHpomUNygituO6FZzDN5u5imsPwZ8DVJ51JovodIWY=";
    sparseCheckout = [
      "packages/sync-core"
      "packages/shared-schema"
      "packages/super-sync-server"
    ];
  };

  # Use the upstream packages only; the root workspace lockfile is generated for
  # this server-only build and lives next to this file. The runtime needs the
  # Prisma CLI for `migrate deploy`, so it is a production dependency here.
  postPatch = ''
      cp ${./package.json} package.json
      cp ${./package-lock.json} package-lock.json

      ${lib.getExe jq} '
        .dependencies.prisma = .devDependencies.prisma
        | del(.devDependencies.prisma)
        | .dependencies = (.dependencies | to_entries | sort_by(.key) | from_entries)
        | .devDependencies = (.devDependencies | to_entries | sort_by(.key) | from_entries)
      ' packages/super-sync-server/package.json > packages/super-sync-server/package.json.new
      mv packages/super-sync-server/package.json.new packages/super-sync-server/package.json

      # public/ is generated at startup (index.html, privacy.html); keep the
      # writable copy in the service's state directory rather than the store.
      substituteInPlace packages/super-sync-server/src/server.ts \
        --replace-fail \
          "const resolvePackageDir = (name: string): string => {" \
          "const resolvePackageDir = (name: string): string => {
    const override = process.env['SUPERSYNC_' + name.toUpperCase() + '_DIR'];
    if (override) {
      return override;
    }"
  '';
in
buildNpmPackage (finalAttrs: {
  pname = "supersync";
  inherit version src;

  __structuredAttrs = true;

  nodejs = nodejs_24;
  npmDepsFetcherVersion = 2;
  npmDeps = fetchNpmDeps {
    name = "supersync-${version}-npm-deps";
    inherit src postPatch;
    hash = "sha256-qT29osj+RcoBRD1KMVpTWihaqKl6qkgiydvh5SeCGsQ=";
    fetcherVersion = 2;
  };
  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    jq
    makeWrapper
  ];

  inherit postPatch;

  env = {
    PRISMA_SCHEMA_ENGINE_BINARY = lib.getExe' prismaEngines "schema-engine";
    PRISMA_QUERY_ENGINE_BINARY = lib.getExe' prismaEngines "query-engine";
    PRISMA_QUERY_ENGINE_LIBRARY = "${prismaEngines}/lib/libquery_engine.node";
    PRISMA_FMT_BINARY = lib.getExe' prismaEngines "prisma-fmt";
    SUPERSYNC_REVISION = rev;
  };

  buildPhase = ''
    runHook preBuild

    npm run build --workspace packages/sync-core
    npm run build --workspace packages/shared-schema

    (cd packages/super-sync-server && npx --no-install prisma generate)
    npm run build --workspace packages/super-sync-server

    npm prune --omit=dev --no-save --ignore-scripts
    (cd packages/super-sync-server && npx --no-install prisma generate)

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    appDir="$out/lib/supersync"
    mkdir -p "$appDir" "$out/bin"

    cp -r packages/super-sync-server/dist "$appDir/dist"
    cp -r packages/super-sync-server/public "$appDir/public"
    cp -r packages/super-sync-server/templates "$appDir/templates"
    cp -r packages/super-sync-server/prisma "$appDir/prisma"
    cp -r packages/super-sync-server/scripts "$appDir/scripts"
    cp packages/super-sync-server/package.json "$appDir/package.json"
    cp -r node_modules "$appDir/node_modules"

    # Keep the workspace package paths that node_modules links to.
    mkdir -p "$appDir/packages"
    cp -r packages/sync-core "$appDir/packages/sync-core"
    cp -r packages/shared-schema "$appDir/packages/shared-schema"
    cp -r packages/super-sync-server "$appDir/packages/super-sync-server"

    makeWrapper ${lib.getExe nodejs_24} "$out/bin/supersync" \
      --add-flags "$appDir/dist/src/index.js" \
      --set-default NODE_ENV production \
      --set-default NODE_OPTIONS --max-old-space-size=768 \
      --set-default PRISMA_SCHEMA_ENGINE_BINARY ${lib.getExe' prismaEngines "schema-engine"} \
      --set-default PRISMA_QUERY_ENGINE_BINARY ${lib.getExe' prismaEngines "query-engine"} \
      --set-default PRISMA_QUERY_ENGINE_LIBRARY ${prismaEngines}/lib/libquery_engine.node \
      --set-default PRISMA_FMT_BINARY ${lib.getExe' prismaEngines "prisma-fmt"}

    cat > "$out/bin/supersync-migrate" <<WRAPPER
    #!${runtimeShell}
    set -euo pipefail
    export PATH="${lib.makeBinPath [ nodejs_24 ]}:$appDir/node_modules/.bin:\$PATH"
    export PRISMA_SCHEMA_ENGINE_BINARY="${lib.getExe' prismaEngines "schema-engine"}"
    export PRISMA_QUERY_ENGINE_BINARY="${lib.getExe' prismaEngines "query-engine"}"
    export PRISMA_QUERY_ENGINE_LIBRARY="${prismaEngines}/lib/libquery_engine.node"
    export PRISMA_FMT_BINARY="${lib.getExe' prismaEngines "prisma-fmt"}"
    export npm_config_offline=true
    export npm_config_update_notifier=false
    cd "$appDir"
    exec ${runtimeShell} scripts/migrate-deploy.sh "\$@"
    WRAPPER
    chmod +x "$out/bin/supersync-migrate"

    runHook postInstall
  '';

  dontStrip = true;

  meta = {
    description = "Sync server for Super Productivity";
    homepage = "https://github.com/super-productivity/super-productivity/tree/${rev}/packages/super-sync-server";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [ nimakalantar ];
    platforms = lib.platforms.unix;
    mainProgram = "supersync";
  };
})
