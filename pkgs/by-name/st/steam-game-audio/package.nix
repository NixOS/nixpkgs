{
  extraBinaries ? [ ],
  stdenvNoCC,
  fetchFromGitHub,
  gnused,
  lib,
}:
stdenvNoCC.mkDerivation {
  pname = "steam-game-audio";
  version = "0-unstable-2026-11-26";

  src = fetchFromGitHub {
    owner = "bockyx";
    repo = "steam-wire";
    rev = "4e685a46894c04f4a5eb9249c6a74a9754d95d57";
    hash = "sha256-2YDc49ztU5EZU6wr/fImwQL2dpPD8LBsA6ZGyeiULSs=";
  };

  phases = [
    "buildPhase"
    "installPhase"
  ];

  nativeBuildInputs = [ gnused ];

  buildPhase = ''
    sed -i -e "s|^local EXTRA_BINARIES = {}$|local EXTRA_BINARIES = ${
      lib.generators.toLua { multiline = false; } extraBinaries
    }|"
  '';

  installPhase = ''
    install -D $src/90-steam-game-audio.conf $out/share/wireplumber/wireplumber.conf.d/90-steam-game-audio.conf
    install -D $src/steam-game-audio.lua $out/share/wireplumber/scripts/steam-game-audio.lua
  '';

  meta = with lib; {
    description = "WirePlumber script to isolate game audio for Steam game recording";
    homepage = "https://github.com/bockyx/steam-wire";
    license = licenses.mit;
    maintainers = with maintainers; [ justdeeevin ];
  };

  __structuredAttrs = true;
  strictDeps = true;
}
