{
  lib,
  stdenv,
  fetchFromGitHub,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "rmv-card";
  version = "0-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "custom-cards";
    repo = "rmv-card";
    rev = "55d191aa0e24d0502dd6380eb44263b709456e12";
    hash = "sha256-BdE31ew8+XjsNncNWw+Q7DaRhk69U83UUCgTt1VEhtc=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp rmv-card.js $out/

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Custom card for the RMV component";
    homepage = "https://github.com/custom-cards/rmv-card";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ hexa ];
    platforms = lib.platforms.all;
  };
}
