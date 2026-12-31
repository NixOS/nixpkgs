{
  lib,
  stdenv,
  cmake,
  darwin,
  fetchFromGitHub,
  libx11,
  mkLibretroCore,
  SDL2,
}:
mkLibretroCore {
  core = "panda3ds";
  version = "0-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "wheremyfoodat";
    repo = "Panda3DS";
    rev = "0e9550ec072e9236edb883349f97b96d60a24822";
    fetchSubmodules = true;
    hash = "sha256-MP7sfIxXp0+os3z82gbS9y7u0AxAKmO0FWywAn8+VGY=";
  };

  extraNativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ darwin.bootstrap_cmds ];
  extraBuildInputs = [ SDL2 ] ++ lib.optionals stdenv.hostPlatform.isLinux [ libx11 ];
  makefile = "Makefile";
  makeFlags = [ "panda3ds_libretro" ];
  cmakeFlags = [
    # Same options as upstream's libretro builds, plus the system SDL2
    (lib.cmakeBool "BUILD_LIBRETRO_CORE" true)
    (lib.cmakeBool "ENABLE_DISCORD_RPC" false)
    (lib.cmakeBool "ENABLE_LUAJIT" false)
    (lib.cmakeBool "ENABLE_METAL" false)
    (lib.cmakeBool "ENABLE_USER_BUILD" true)
    (lib.cmakeBool "ENABLE_VULKAN" false)
    (lib.cmakeBool "USE_SYSTEM_SDL2" true)
  ];

  meta = {
    description = "Port of Panda3DS to libretro";
    homepage = "https://github.com/wheremyfoodat/Panda3DS";
    license = lib.licenses.gpl3Only;
  };
}
