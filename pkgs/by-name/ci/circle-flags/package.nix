{
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "circle-flags";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.8.0";
=======
<<<<<<< HEAD
  version = "2.8.0";
=======
  version = "2.9.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.9.0";
=======
  version = "2.8.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "HatScripts";
    repo = "circle-flags";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Wa59G8ov/S89BABtpey/ueplztiYIUXrSDg72wG74jQ=";
=======
<<<<<<< HEAD
    hash = "sha256-Wa59G8ov/S89BABtpey/ueplztiYIUXrSDg72wG74jQ=";
=======
    hash = "sha256-UQuYLuk7CIKByMfWAfpqfgK/7DQ0/gbhopQKNDWwUKE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-UQuYLuk7CIKByMfWAfpqfgK/7DQ0/gbhopQKNDWwUKE=";
=======
    hash = "sha256-Wa59G8ov/S89BABtpey/ueplztiYIUXrSDg72wG74jQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    mv flags $out/share/circle-flags-svg

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/HatScripts/circle-flags";
    description = "Collection of 400+ minimal circular SVG country and state flags";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bobby285271 ];
    platforms = lib.platforms.all;
  };
})
