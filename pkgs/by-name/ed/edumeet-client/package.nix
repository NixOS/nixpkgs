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
  version = "4.2-20261209-stable";

  src = fetchFromGitHub {
    owner = "edumeet";
    repo = "edumeet-client";
    rev = "326b8622221401f55d198a69b8275c6e68ac54d0";
    hash = "sha256-DAW3fBq1P6/disT/Z3EuWRX2i5W5pxJYWPWBeIvb024=";
  };

  patches = [
    (replaceVars ./yarn-fix.patch {
      YARN_LOCKFILE_VERSION_PLACEHOLDER = yarn-berry.lockfileVersion;
    })
  ];

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit (finalAttrs) src missingHashes patches;
    hash = "sha256-4q52L0wZcMPfQFX4KFkI8gJAxtf5b5CcPG+tpyMX90M=";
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
    maintainers = [ ];
    platforms = lib.platforms.all;
  };
})
