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
  version = "4.2-20261209-stable"; # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-room-server";
    rev = "5559f64724659f44ee56bad98c27906235be12e9";
    hash = "sha256-cOPvNwZnQPr90b/OV/DHI27TZFOGVePGZp8s2vDUn0E=";
  };

  patches = [
    (replaceVars ./yarn-fix.patch {
      YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry.lockfileVersion;
    })
  ];

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes patches;
    hash = "sha256-i3UbOAcVdbYxIhKMk+gwBMLMDZv4Ens3mZh2wnEdWZ0=";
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
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
