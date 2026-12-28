{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "skyemu";
  version = "0-unstable-2026-12-20";

  src = fetchFromGitHub {
    owner = "skylersaleh";
    repo = "SkyEmu";
    rev = "c40cef7797143a37ae57dc771cd32899e02191f9";
    hash = "sha256-F4jlPW76Nc7LNAUlA0NF5nT72ockaM52CcYUQUmALYM=";
  };

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  makeFlags = [ "skyemu_libretro" ];
  cmakeFlags = [
    (lib.cmakeBool "RETRO_CORE_ONLY" true)
    # Otherwise read with git, the core reports "(Modified Local Build)"
    (lib.cmakeFeature "GIT_COMMIT_HASH" (lib.substring 0 7 finalAttrs.src.rev))
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "CMAKE_OSX_ARCHITECTURES" stdenv.hostPlatform.darwinArch)
  ];

  meta = {
    description = "Game Boy, Game Boy Color, Game Boy Advance and DS emulator core for libretro";
    homepage = "https://github.com/skylersaleh/SkyEmu";
    license = with lib.licenses; [
      mit
      bsd2 # DraStic BIOS
    ];
  };
})
