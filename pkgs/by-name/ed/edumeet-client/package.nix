{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  nodejs,
  yarn-berry_4,
  nixosTests,
}:

let
  yarn-berry = yarn-berry_4;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "edumeet-client";
  version = "4.2-20261216-stable";

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-client";
    rev = "c80eda3c780f966dd0ade1cfa84b67eb4a41ff3b";
    hash = "sha256-gRxFyGiDXmof9miVYLmBB50PElMePXYLRgrEzUJNZMw=";
  };

  patches = [
    (replaceVars ./yarn-fix.patch {
      YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry.lockfileVersion;
    })
  ];

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes patches;
    hash = "sha256-Epc2pNB9PgXmnqz7+2G7gFQMwlYzyJXwuCVVV1DVV8Y=";
  };

  nativeBuildInputs = [
    nodejs
    yarn-berry
    yarn-berry.yarnBerryConfigHook
  ];

  buildPhase = ''
    runHook preBuild

    yarn run build

    runHook postBuild
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    yarn test

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    cp -r build $out

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  passthru = {
    updateScript = {
      command = [ ./update.py ];
      supportedFeatures = [ "commit" ];
    };
  }
  // lib.optionalAttrs stdenv.hostPlatform.isLinux {
    tests.edumeet = nixosTests.edumeet;
  };

  meta = {
    description = "Web client for eduMEET WebRTC meeting service";
    homepage = "https://github.com/edumeet/edumeet-client";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    teams = with lib.teams; [ ngi ];
  };
})
