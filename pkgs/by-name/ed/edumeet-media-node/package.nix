{
  lib,
  stdenv,
  callPackage,
  fetchFromGitHub,
  nodejs,
  yarn-berry_4,
  makeBinaryWrapper,
  python3,
}:

let
  yarn-berry = yarn-berry_4;
  mediasoupWorker = callPackage ./mediasoup-worker.nix { };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "edumeet-media-node";
  version = "4.2-20261216-stable"; # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-media-node";
    rev = "a7fa1adaea6b634c041d122f42456d04aa9437c5";
    hash = "sha256-ltfcgvZydZelp43Y2LCIFUtR7h+Pb1qbm4w3ooOh9ik=";
  };

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-iGsxPYNiR+qvYVMElhiVMz/mSy6U6VU2hWIeusSMWEs=";
  };

  nativeBuildInputs = [
    nodejs
    yarn-berry
    yarn-berry.yarnBerryConfigHook
    makeBinaryWrapper
    (python3.withPackages (ps: [ ps.setuptools ]))
  ];

  preConfigure = ''
    export MEDIASOUP_WORKER_BIN="${lib.getExe mediasoupWorker}"
  '';

  buildPhase = ''
    runHook preBuild

    yarn run build

    runHook postBuild
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    yarn run test:unit

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib/edumeet-media-node
    cp -r dist package.json $out/lib/edumeet-media-node/
    if [ -d certs ]; then
      cp -r certs $out/lib/edumeet-media-node/
    fi

    yarn workspaces focus --production
    rm -rf node_modules/.bin
    cp -r node_modules $out/lib/edumeet-media-node/

    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/edumeet-media-node \
      --add-flags "$out/lib/edumeet-media-node/dist/server.js" \
      --set MEDIASOUP_WORKER_BIN "${lib.getExe mediasoupWorker}"

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  passthru = {
    inherit mediasoupWorker;
  };

  meta = {
    description = "Media node SFU server for eduMEET WebRTC meeting service";
    homepage = "https://github.com/edumeet/edumeet-media-node";
    license = lib.licenses.mit;
    mainProgram = "edumeet-media-node";
    platforms = lib.platforms.linux;
    teams = with lib.teams; [ ngi ];
  };
})
