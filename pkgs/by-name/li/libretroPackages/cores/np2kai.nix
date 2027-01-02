{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore rec {
  core = "np2kai";
  version = "0-unstable-2026-09-05";

  src = fetchFromGitHub {
    owner = "AZO234";
    repo = "NP2kai";
    rev = "5939e0c6d5985c4c08fc70f289a83290e5d3e6f7";
    hash = "sha256-b7l/0V9+Wb7ytVCq9oNESLqbZTKJGaICT8A4v/YMXEA=";
    fetchSubmodules = true;
  };

  makeFlags = [
    # See https://github.com/AZO234/NP2kai/tags
    "NP2KAI_VERSION=rev.22"
    "NP2KAI_HASH=${builtins.substring 0 7 src.rev}"
    # Defaults to C++11 on darwin, but std::make_unique needs C++14
    "CXX_VER="
  ];

  # Fix build with GCC 14
  env.NIX_CFLAGS_COMPILE = toString [
    "-Wno-error=incompatible-pointer-types"
    "-Wno-error=int-conversion"
  ];

  postPatch = ''
    # Missing from the list of sources, which leaves the core with undefined symbols
    substituteInPlace sdl/Makefile.common \
      --replace-fail '$(NP2_PATH)/sound/adpcmc.c' '$(NP2_PATH)/sound/adpcmc.c $(NP2_PATH)/sound/ymzadpcmc.c $(NP2_PATH)/sound/ymzadpcmg.c'

    # Use the deployment target of nixpkgs
    substituteInPlace sdl/Makefile.libretro \
      --replace-fail '-mmacosx-version-min=10.7' ""
  '';

  preBuild = "cd sdl";

  meta = {
    description = "Neko Project II kai libretro port";
    homepage = "https://github.com/AZO234/NP2kai";
    license = lib.licenses.mit;
  };
}
