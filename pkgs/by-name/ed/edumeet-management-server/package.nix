{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  nodejs,
  yarn-berry_4,
  makeBinaryWrapper,
}:

let
  yarn-berry = yarn-berry_4;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "edumeet-management-server";
  version = "4.2-20261216-stable"; # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-management-server";
    rev = "30235f4adf0d51d4374afd2127b59a5cb9ceeeab";
    hash = "sha256-0tP3vkHnjbe56w7m4/IlELGswfKJjHpqa+RKvoq405s=";
  };

  patches = [
    (replaceVars ./yarn-fix.patch {
      YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry.lockfileVersion;
    })
  ];

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes patches;
    hash = "sha256-xITfnM3lw1Rpl894Jiw5vtYFXu3yQYm1UkMIALqCHMg=";
  };

  nativeBuildInputs = [
    nodejs
    yarn-berry
    yarn-berry.yarnBerryConfigHook
    makeBinaryWrapper
  ];

  buildPhase = ''
    runHook preBuild

    yarn compile
    ./node_modules/.bin/tsc \
      --outDir dist/migrations \
      --rootDir migrations \
      --module commonjs \
      --moduleResolution node \
      --esModuleInterop \
      --target es2022 \
      --skipLibCheck \
      migrations/*.ts

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/edumeet-management-server
    cp -r dist config public package.json $out/lib/edumeet-management-server/

    yarn workspaces focus --production
    rm -rf node_modules/.bin
    cp -r node_modules $out/lib/edumeet-management-server/

    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/edumeet-management-server \
      --add-flags "$out/lib/edumeet-management-server/dist/src/index.js"

    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/edumeet-management-migrate \
      --add-flags "$out/lib/edumeet-management-server/node_modules/knex/bin/cli.js" \
      --add-flags "migrate:latest" \
      --add-flags "--knexfile" \
      --add-flags "$out/lib/edumeet-management-server/dist/knexfile.js" \
      --add-flags "--migrations-directory" \
      --add-flags "$out/lib/edumeet-management-server/dist/migrations"

    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/edumeet-management-set-password \
      --add-flags "$out/lib/edumeet-management-server/dist/src/scripts/setPassword.js"

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Management server for eduMEET WebRTC meeting service";
    homepage = "https://github.com/edumeet/edumeet-management-server";
    license = lib.licenses.mit;
    mainProgram = "edumeet-management-server";
    platforms = lib.platforms.linux;
    teams = with lib.teams; [ ngi ];
  };
})
