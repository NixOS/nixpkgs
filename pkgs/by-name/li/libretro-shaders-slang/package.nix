{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  unstableGitUpdater,
}:

stdenvNoCC.mkDerivation {
  pname = "libretro-shaders-slang";
  version = "0-unstable-2026-12-04";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "slang-shaders";
    rev = "04d615b86b236e391a12306cb5feefc68d408e3c";
    hash = "sha256-tS4KkI9DiL1LO91EGEc65C81zZ1UKizrjjWL7bfWOSg=";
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
