{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
  faketty,
  openssl,
  prisma_7,
  prisma-engines_7,
  runtimeShell,
  nixosTests,
}:

buildNpmPackage (finalAttrs: {
  pname = "ghostfolio";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.101.0";
=======
<<<<<<< HEAD
  version = "3.101.0";
=======
  version = "3.104.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.104.0";
=======
  version = "3.101.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "ghostfolio";
    repo = "ghostfolio";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-r+nPg7DnSpvbjYKZC66q8oSeuJlAQXwldsOlu/1WmF8=";
=======
<<<<<<< HEAD
    hash = "sha256-r+nPg7DnSpvbjYKZC66q8oSeuJlAQXwldsOlu/1WmF8=";
=======
    hash = "sha256-te2CMp8ttvE4FKxYiQQcVkpFNzxhIE9I8rC8GTEIUBM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-te2CMp8ttvE4FKxYiQQcVkpFNzxhIE9I8rC8GTEIUBM=";
=======
    hash = "sha256-r+nPg7DnSpvbjYKZC66q8oSeuJlAQXwldsOlu/1WmF8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # populate values that require us to use git. By doing this in postFetch we
    # can delete .git afterwards and maintain better reproducibility of the src.
    leaveDotGit = true;
    postFetch = ''
      date -u -d "@$(git -C $out log -1 --pretty=%ct)" +%s%3N > $out/SOURCE_DATE_EPOCH
      find "$out" -name .git -print0 | xargs -0 rm -rf
    '';
  };

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-7E2Tyqts2lIASqO2FcnJLUpQZqCb7Ywx3oO2mmwhgbI=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-7E2Tyqts2lIASqO2FcnJLUpQZqCb7Ywx3oO2mmwhgbI=";
=======
  npmDepsHash = "sha256-KWbXkYJXYoTRkqRmVnWRssWJv1iD33ShrdMf86mgg7A=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-KWbXkYJXYoTRkqRmVnWRssWJv1iD33ShrdMf86mgg7A=";
=======
  npmDepsHash = "sha256-7E2Tyqts2lIASqO2FcnJLUpQZqCb7Ywx3oO2mmwhgbI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  postPatch = ''
    substituteInPlace replace.build.mjs \
      --replace-fail 'new Date()' "new Date(''$(<SOURCE_DATE_EPOCH))"
    # SyntaxError: Named export 'PrismaClient' not found
    substituteInPlace prisma/seed.mts \
      --replace-fail "import { PrismaClient } from '@prisma/client';" \
        "import prismaClientPkg from '@prisma/client'; const { PrismaClient } = prismaClientPkg;"
    # storybook output is not used, skip it
    substituteInPlace package.json --replace-fail "nx run ui:build-storybook" "true"
  '';

  nativeBuildInputs = [
    prisma_7
    faketty
  ];

  # Disallow cypress from downloading binaries in sandbox
  env.CYPRESS_INSTALL_BINARY = "0";

  buildPhase = ''
    runHook preBuild

    prisma generate

    # Workaround for https://github.com/nrwl/nx/issues/22445
    faketty npm run build:production

    npm prune --omit=dev --no-save

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -r {node_modules,prisma} dist/apps/api/

    mkdir -p $out/lib/ghostfolio
    cp -r dist/apps/{api,client} "$out/lib/ghostfolio/"

    substituteInPlace .config/prisma.ts \
      --replace-fail "__dirname, '..', 'prisma'" "'$out/lib/ghostfolio/api/prisma'" \
      --replace-fail "node " "${lib.getExe nodejs} "
    install -Dm444 .config/prisma.ts "$out/lib/ghostfolio/api/prisma.config.ts"

    makeWrapper ${lib.getExe nodejs} "$out/bin/ghostfolio" \
      --add-flags "$out/lib/ghostfolio/api/main" "''${user_args[@]}" \
      --prefix PATH : ${lib.makeBinPath [ openssl ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ openssl ]} \
      ${lib.concatStringsSep " " (
        lib.mapAttrsToList (name: value: "--set ${name} ${lib.escapeShellArg value}") {
          PRISMA_SCHEMA_ENGINE_BINARY = lib.getExe' prisma-engines_7 "schema-engine";
          PRISMA_QUERY_ENGINE_BINARY = lib.getExe' prisma-engines_7 "query-engine";
          PRISMA_QUERY_ENGINE_LIBRARY = "${prisma-engines_7}/lib/libquery_engine.node";
          PRISMA_INTROSPECTION_ENGINE_BINARY = lib.getExe' prisma-engines_7 "introspection-engine";
          PRISMA_FMT_BINARY = lib.getExe' prisma-engines_7 "prisma-fmt";
        }
      )}

    cat > $out/bin/ghostfolio-migrate <<EOF
    #!${runtimeShell}
    set -euo pipefail
    ${lib.getExe prisma_7} migrate deploy --config "$out/lib/ghostfolio/api/prisma.config.ts"
    ${lib.getExe prisma_7} db seed --config "$out/lib/ghostfolio/api/prisma.config.ts"
    EOF
    chmod +x $out/bin/ghostfolio-migrate

    # For compatibility
    mkdir -p $out/lib/node_modules
    ln -sr $out/lib/ghostfolio $out/lib/node_modules/ghostfolio

    runHook postInstall
  '';

  # Remove dev deps not needed at runtime
  preFixup = ''
    find $out/lib -name "*.py" -delete
    apiModules="$out/lib/ghostfolio/api/node_modules"
    rm -rf \
      "$out/lib/ghostfolio/client/development" \
      "$apiModules"/sass-embedded* \
      "$apiModules"/{@,}esbuild \
      "$apiModules"/{@,}rollup \
      "$apiModules"/@rolldown \
      "$apiModules"/@parcel/watcher-* \
      "$apiModules"/typescript \
      "$apiModules"/.{bin,cache} \
  '';

  passthru.tests = {
    inherit (nixosTests) ghostfolio;
  };

  meta = {
    description = "Open Source Wealth Management Software";
    homepage = "https://github.com/ghostfolio/ghostfolio";
    changelog = "https://github.com/ghostfolio/ghostfolio/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ moraxyc ];
    mainProgram = "ghostfolio";
  };
})
