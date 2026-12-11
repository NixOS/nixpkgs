{
  lib,
  stdenvNoCC,
<<<<<<< HEAD
<<<<<<< HEAD
  fetchFromGitHub,
=======
<<<<<<< HEAD
  fetchFromGitHub,
=======
  fetchFromForgejo,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchFromForgejo,
=======
  fetchFromGitHub,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "arashi";
  version = "25.10";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src = fetchFromGitHub {
    owner = "0hStormy";
    repo = "Arashi";
    tag = finalAttrs.version;
    hash = "sha256-NdsHnN3yd8i4g90BrFr6m1HGYr3WrFvULLXyY1MhOA8=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src = fetchFromForgejo {
    domain = "git.0stormy.xyz";
    owner = "stormy";
    repo = "Arashi";
    tag = finalAttrs.version;
    hash = "sha256-Og0kO018Fk+8uBx40FRZF9B1lnAATPTKmT7A3r36GAA=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  src = fetchFromGitHub {
    owner = "0hStormy";
    repo = "Arashi";
    tag = finalAttrs.version;
    hash = "sha256-NdsHnN3yd8i4g90BrFr6m1HGYr3WrFvULLXyY1MhOA8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons/Arashi
    cp -r . $out/share/icons/Arashi/

    runHook postInstall
  '';

  meta = {
    description = "Arashi icon theme";
    homepage = "https://github.com/0hStormy/Arashi";
    license = lib.licenses.cc-by-sa-40;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ ritascarlet ];
  };
})
