{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  unstableGitUpdater,
}:

stdenvNoCC.mkDerivation {
  pname = "kitty-themes";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-05";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-05";
=======
  version = "0-unstable-2026-12-11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-11";
=======
  version = "0-unstable-2026-11-05";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "kovidgoyal";
    repo = "kitty-themes";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "2c03004345b5ef42d5b78fb6273c8622223922e4";
    hash = "sha256-qcisEN6OI68s0s36Xh716r+GjTViIF1Ih3RpyEa3vvo=";
=======
<<<<<<< HEAD
    rev = "2c03004345b5ef42d5b78fb6273c8622223922e4";
    hash = "sha256-qcisEN6OI68s0s36Xh716r+GjTViIF1Ih3RpyEa3vvo=";
=======
    rev = "c1402608683cb10ae914ed8b8b54176637ebc8ea";
    hash = "sha256-wMaykwdI1Gh3U9fPZJxEowweCbXitf2B0dYmp8mZAEE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "c1402608683cb10ae914ed8b8b54176637ebc8ea";
    hash = "sha256-wMaykwdI1Gh3U9fPZJxEowweCbXitf2B0dYmp8mZAEE=";
=======
    rev = "2c03004345b5ef42d5b78fb6273c8622223922e4";
    hash = "sha256-qcisEN6OI68s0s36Xh716r+GjTViIF1Ih3RpyEa3vvo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 -t $out/share/kitty-themes/ themes.json
    mv themes $out/share/kitty-themes

    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    homepage = "https://github.com/kovidgoyal/kitty-themes";
    description = "Themes for the kitty terminal emulator";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ sigmanificient ];
    platforms = lib.platforms.all;
  };
}
