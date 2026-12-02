{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  unstableGitUpdater,
}:

stdenvNoCC.mkDerivation {
  pname = "libretro-shaders-slang";
  version = "0-unstable-2026-11-29";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "slang-shaders";
    rev = "5abc83746610d90cced73d6fbe66538a2335fee1";
    hash = "sha256-CSUHHqG8FcvBtTepR+o+TEwYwptHWscnfWeup9JMIwg=";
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
