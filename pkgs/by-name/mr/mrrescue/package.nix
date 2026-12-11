{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  love,
<<<<<<< HEAD
<<<<<<< HEAD
  lua5_2_compat,
=======
<<<<<<< HEAD
  lua5_2_compat,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  lua5_2_compat,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  makeWrapper,
  makeDesktopItem,
  strip-nondeterminism,
  zip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mrrescue";
  version = "1.02d-unstable-2018-08-18";

  desktopItem = makeDesktopItem {
    name = "mrrescue";
    exec = "mrrescue";
    icon = fetchurl {
      url = "http://tangramgames.dk/img/thumb/mrrescue.png";
      hash = "sha256-Ewjusxz+cML72++nArcPjBqGp7gbdjUAZCEGUIGDqvg=";
    };
    comment = "Arcade-style fire fighting game";
    desktopName = "Mr. Rescue";
    genericName = "mrrescue";
    categories = [ "Game" ];
  };

  src = fetchFromGitHub {
    owner = "SimonLarsen";
    repo = "mrrescue";
    rev = "a5be73c60acb8d1be506f7b5e48e784492ba96ce";
    hash = "sha256-UDfMgE7LyyXioURclA56Kx+bTrwMNDPR3evCRJ3reRM=";
  };

  nativeBuildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
    lua5_2_compat
=======
<<<<<<< HEAD
    lua5_2_compat
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    lua5_2_compat
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    love
    makeWrapper
    strip-nondeterminism
    zip
  ];

  buildPhase = ''
    runHook preBuild
    zip -9 -r mrrescue.love ./*
    strip-nondeterminism --type zip mrrescue.love
    runHook postBuild
  '';

  installPhase = ''
    mkdir -p $out/bin
    mkdir -p $out/share/games/lovegames

    cp -v mrrescue.love $out/share/games/lovegames/mrrescue.love

    makeWrapper ${lib.getExe love} $out/bin/mrrescue --add-flags $out/share/games/lovegames/mrrescue.love

    chmod +x $out/bin/mrrescue
    mkdir -p $out/share/applications
    ln -s ${finalAttrs.desktopItem}/share/applications/* $out/share/applications/
  '';

  meta = {
    description = "Arcade-style fire fighting game";
    homepage = "https://github.com/SimonLarsen/mrrescue";
    mainProgram = "mrrescue";
    maintainers = [ ];
    platforms = love.meta.platforms;
    license = lib.licenses.zlib;
    downloadPage = "http://tangramgames.dk/games/mrrescue";
  };

})
