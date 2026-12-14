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
  pname = "edumeet-room-server";
  version = "4.2-20261216-stable"; # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-room-server";
    rev = "131824f9621a3c56ec9fa2deb5b8cca7f670f095";
    hash = "sha256-nOWwdzjfYUrasaAfsuffalSQw992kOzkxGexK+my8yk=";
  };

  patches = [
    (replaceVars ./yarn-fix.patch {
      YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry.lockfileVersion;
    })
  ];

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes patches;
    hash = "sha256-WQgeWk5CBjFDkB4MjmGwX/KDSa8tFtXh7Sr3UymScWY=";
  };

  nativeBuildInputs = [
    nodejs
    yarn-berry
    yarn-berry.yarnBerryConfigHook
    makeBinaryWrapper
  ];

  # edumeet-room-server only imports TypeScript types from mediasoup and does not
  # spawn mediasoup-worker at runtime; skip downloading/building the worker binary.
  preConfigure = ''
    export MEDIASOUP_WORKER_BIN=disabled
  '';

  buildPhase = ''
    runHook preBuild

    yarn run build

    runHook postBuild
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    # Ignore .yarn/checkouts populated by yarnBerryConfigHook so Jest does not
    # pick up tests from checked-out git dependencies (e.g. edumeet-common).
    yarn run test:unit --testPathIgnorePatterns '/\.yarn/'

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/edumeet-room-server
    cp -r dist config package.json $out/lib/edumeet-room-server/

    yarn workspaces focus --production
    rm -rf node_modules/.bin
    cp -r node_modules $out/lib/edumeet-room-server/

    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/edumeet-room-server \
      --add-flags "$out/lib/edumeet-room-server/dist/server.js"

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Room signaling server for eduMEET WebRTC meeting service";
    homepage = "https://github.com/edumeet/edumeet-room-server";
    license = lib.licenses.mit;
    mainProgram = "edumeet-room-server";
    platforms = lib.platforms.linux;
    teams = with lib.teams; [ ngi ];
  };
})
