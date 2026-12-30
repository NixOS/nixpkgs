{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
  unstableGitUpdater,
}:
mkLibretroCore {
  core = "ymir";
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "warmenhoven";
    repo = "Emir";
    rev = "046041709557efcb1b718461e9c164d331fdd994";
    fetchSubmodules = true;
    hash = "sha256-v2lgJS7TT3ODGG7ajUfd4NUhGvRaYT6awoor0AjyJpQ=";
  };

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  cmakeFlags = [
    # Same options as upstream's libretro builds
    (lib.cmakeBool "Ymir_DEV_BUILD" false)
    (lib.cmakeBool "Ymir_ENABLE_GPU_API" false)
    (lib.cmakeBool "Ymir_ENABLE_LIBRETRO" true)
  ];
  postBuild = "cd apps/ymir-libretro";

  # The libretro core only exists on this branch
  passthru.updateScript = unstableGitUpdater {
    branch = "libretro";
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Port of Ymir to libretro";
    homepage = "https://github.com/warmenhoven/Emir";
    license = lib.licenses.gpl3Only;
  };
}
