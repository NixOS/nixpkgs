{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "itg3encore";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
  version = "0-unstable-2026-12-03";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-03";
=======
  version = "0-unstable-2026-11-30";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "DarkBahamut162";
    repo = "itg3encore";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "02d545281d42b4f319920856e04bcb37955b53da";
    hash = "sha256-ghk3kAv/O7KmXd1SAezd2ro8/HhbXR2r9aoH2Axc9bY=";
=======
<<<<<<< HEAD
    rev = "02d545281d42b4f319920856e04bcb37955b53da";
    hash = "sha256-ghk3kAv/O7KmXd1SAezd2ro8/HhbXR2r9aoH2Axc9bY=";
=======
    rev = "33fa0a7e9211cece3f8e753efd86f634ead0d1c6";
    hash = "sha256-3HPaiw5hSdPH9i/aFMZE+KS2H+1LgYgH+xULUwH86NQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "33fa0a7e9211cece3f8e753efd86f634ead0d1c6";
    hash = "sha256-3HPaiw5hSdPH9i/aFMZE+KS2H+1LgYgH+xULUwH86NQ=";
=======
    rev = "02d545281d42b4f319920856e04bcb37955b53da";
    hash = "sha256-ghk3kAv/O7KmXd1SAezd2ro8/HhbXR2r9aoH2Axc9bY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postInstall = ''
    mkdir -p "$out/itgmania/Themes/ITG3Encore"
    mv * "$out/itgmania/Themes/ITG3Encore"
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "An upgraded port of ITG3's Encore theme";
    homepage = "https://github.com/DarkBahamut162/itg3encore";
    # https://github.com/DarkBahamut162/itg3encore/issues/16
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
