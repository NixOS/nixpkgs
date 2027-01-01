{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  unstableGitUpdater,
  nodejs,
  asar,
  unzip,
  discord-electron,
  discord-electron-ptb,
  discord-electron-canary,
  discord-electron-development,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openasar";
  version = "0-unstable-2026-07-24";

  src = fetchFromGitHub {
    owner = "GooseMod";
    repo = "OpenAsar";
    rev = "5a44615cad9db23ae57573c498b26bae4e6e255b";
    hash = "sha256-aKyhFsecE1nRYYQVSYPUm5MY69dfEv2MnmiyVxfrwhk=";
  };

  patches = [
    # Remove when upstream fix gets merged: https://github.com/GooseMod/OpenAsar/pull/262
    ./readonly-modules-dir.patch
  ];
  postPatch = ''
    # Hardcode unzip path
    substituteInPlace ./src/updater/moduleUpdater.js \
      --replace \'unzip\' \'${unzip}/bin/unzip\'

    # Fix for videos and GIFs not playing
    substituteInPlace src/cmdSwitches.js \
      --replace-fail 'libopenh264-2.5.1-linux64.7.so' 'libopenh264-2.7.0-linux64.8.so' \
      --replace-fail 'EnableDrDc,' ""

    # Remove auto-update feature
    echo "module.exports = async () => log('AsarUpdate', 'Removed');" > ./src/asarUpdate.js
  '';

  buildPhase = ''
    runHook preBuild

    bash scripts/injectPolyfills.sh
    substituteInPlace src/index.js --replace 'nightly' '${finalAttrs.version}'
    ${nodejs}/bin/node scripts/strip.js
    ${asar}/bin/asar pack src app.asar

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install app.asar $out

    runHook postInstall
  '';

  doCheck = false;

  passthru = {
    updateScript = unstableGitUpdater {
      # Only has a "nightly" tag (untaged version 0.2 is latest) see https://github.com/GooseMod/OpenAsar/commit/8f79dcef9b1f7732421235a392f06e5bd7382659
      hardcodeZeroVersion = true;
    };
    tests = lib.genAttrs' [
      discord-electron
      discord-electron-ptb
      discord-electron-canary
      discord-electron-development
    ] (p: lib.nameValuePair p.pname p.tests.withOpenASAR);
  };

  meta = {
    description = "Open-source alternative of Discord desktop's \"app.asar\"";
    homepage = "https://openasar.dev";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      Scrumplex
      jopejoe1
    ];
    platforms = nodejs.meta.platforms;
  };
})
