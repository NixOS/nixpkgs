{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  unstableGitUpdater,
}:

stdenvNoCC.mkDerivation {
  pname = "libretro-database";
  version = "1.22.1-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-database";
    rev = "ebd053693daaf0b355afad39ef9a0d4d0c892f2f";
    hash = "sha256-d8yk20dNFkum7lir0y6czg4Qb+9xWKjv4ZGLoMjySqU=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  dontConfigure = true;
  dontBuild = true;

  makeFlags = [ "PREFIX=$(out)" ];

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/libretro-database/LICENSE"
    install -Dm644 README.md "$out/share/doc/libretro-database/README.md"
  '';

  passthru.updateScript = unstableGitUpdater {
    tagPrefix = "v";
  };

  meta = {
    description = "Game databases, cheat codes and database cursors for RetroArch";
    homepage = "https://github.com/libretro/libretro-database";
    license = lib.licenses.cc-by-sa-40;
    teams = [ lib.teams.libretro ];
    platforms = lib.platforms.all;
  };
}
