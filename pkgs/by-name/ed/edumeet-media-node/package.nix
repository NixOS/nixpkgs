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
  version = "4.2-20261209-stable"; # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-media-node";
    rev = "25e8c5b27c05e2dd7201db197659ba3b05596e0f";
    hash = "sha256-JmGUiIeiAUvFRTd34cI3Bgf6LD1R2aQ66W6pgEeegVs=";
  };

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes;
    hash = "sha256-yUJ3IRpMX1jY59ChoMYB1qeuXlQNpCRdL+PHr/vdYdg=";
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
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
