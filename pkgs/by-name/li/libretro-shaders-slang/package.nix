{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  unstableGitUpdater,
}:

stdenvNoCC.mkDerivation {
  pname = "libretro-shaders-slang";
  version = "0-unstable-2026-12-30";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "slang-shaders";
    rev = "b928704cf8fc74e815509045270bcdbbfce24b29";
    hash = "sha256-80CVhQkkkQ/fy+z+h8u/s1/kZP3sYC2SVwcLk491I8w=";
  };

  dontConfigure = true;
  dontBuild = true;
  installFlags = "PREFIX=${placeholder "out"}";

  # upstream has no tags
  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "Slang shaders for use with RetroArch's shader system";
    homepage = "https://github.com/libretro/slang-shaders";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.nadiaholmquist ];
    teams = [ lib.teams.libretro ];
    platforms = lib.platforms.all;
  };
}
