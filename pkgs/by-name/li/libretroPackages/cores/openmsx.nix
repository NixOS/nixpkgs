{
  lib,
  stdenv,
  fetchFromGitHub,
  freetype,
  glew,
  libGL,
  libpng,
  mkLibretroCore,
  pkg-config,
  python3,
  sdl3,
  sdl3-ttf,
  tcl,
}:
let
  # RetroArch links to SDL2, which has the same symbol names. The core only
  # needs events and surfaces
  sdl3Static = sdl3.overrideAttrs (old: {
    cmakeFlags = old.cmakeFlags ++ [
      (lib.cmakeBool "BUILD_SHARED_LIBS" false)
      (lib.cmakeBool "SDL_DEPS_SHARED" true)
      (lib.cmakeBool "SDL_AUDIO" false)
      (lib.cmakeBool "SDL_HAPTIC" false)
      (lib.cmakeBool "SDL_JOYSTICK" false)
      (lib.cmakeBool "SDL_UNIX_CONSOLE_BUILD" true)
      (lib.cmakeBool "SDL_VIDEO" false)
    ];
    doCheck = false;
  });
  sdl3TtfStatic = (sdl3-ttf.override { sdl3 = sdl3Static; }).overrideAttrs (old: {
    cmakeFlags = old.cmakeFlags ++ [
      (lib.cmakeBool "BUILD_SHARED_LIBS" false)
      (lib.cmakeBool "SDLTTF_HARFBUZZ" false)
      (lib.cmakeBool "SDLTTF_PLUTOSVG" false)
    ];
  });
in
mkLibretroCore (finalAttrs: {
  core = "openmsx";
  version = "0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "WizzardSK";
    repo = "openmsx-libretro";
    rev = "02184f72dfb1e4ee13a403f95eedd2ee79eb76d0";
    hash = "sha256-xNxKkw7S8jLk8fHwejNbQ7rVhkJzILmJGgCTo780sk4=";
  };

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace build/probe.py \
      --replace-fail "distroRoot = '/usr/local'" "distroRoot = None"
  '';

  extraNativeBuildInputs = [
    libpng # libpng-config
    pkg-config
    python3
  ];

  extraBuildInputs = [
    freetype
    glew
    libpng
    sdl3Static
    sdl3TtfStatic
    tcl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ libGL ];

  env = {
    LIBRETRO = "true";
    LIBRETRO_COMMIT = builtins.substring 0 7 finalAttrs.src.rev;
    NIX_LDFLAGS = "-lfreetype"; # for the static SDL3_ttf
    OPENMSX_TARGET_CPU = stdenv.hostPlatform.parsed.cpu.name;
    OPENMSX_TARGET_OS = stdenv.hostPlatform.parsed.kernel.name;
    TCL_CONFIG = "${tcl}/lib";
  };

  makefile = "GNUmakefile";

  postBuild = "cd derived/*/lib";

  meta = {
    description = "Port of openMSX to libretro";
    homepage = "https://github.com/WizzardSK/openmsx-libretro";
    license = with lib.licenses; [
      boost # utf8 headers
      bsd2 # C-BIOS
      bsd3 # ymfm
      gpl2Plus
      mit # Dear ImGui
    ];
  };
})
