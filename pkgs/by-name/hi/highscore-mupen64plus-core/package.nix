{
  lib,
  stdenv,
  fetchFromGitHub,
  nasm,
  pkg-config,
  which,
  libGL,
  libhighscore,
  libpng,
  minizip,
  SDL2,
  vulkan-headers,
  vulkan-loader,
  zlib,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "highscore-mupen64plus-core";
  version = "0-unstable-2026-12-03";

  src = fetchFromGitHub {
    owner = "mupen64plus";
    repo = "mupen64plus-core";
    rev = "f215da56a150683005813e6795ed473a4d45bf2f";
    hash = "sha256-0uNLQs5/B5tVXMWOImEwAT+BlFfvxkB0b/upRqMJpp8=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    which
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [
    nasm
  ];

  buildInputs = [
    libGL
    libpng
    minizip
    SDL2
    vulkan-headers
    vulkan-loader
    zlib
  ];

  # Same options as Highscore's Flatpak
  makeFlags = [
    "--directory=projects/unix"
    "HOST_CPU=${stdenv.hostPlatform.parsed.cpu.name}"
    "PREFIX=${placeholder "out"}"
    "OSD=0"
    "NEW_DYNAREC=1"
  ];

  buildFlags = [ "all" ];

  enableParallelBuilding = true;

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Mupen64Plus core library built for Highscore";
    homepage = "https://github.com/mupen64plus/mupen64plus-core";
    license = lib.licenses.gpl2Plus;
    inherit (libhighscore.meta) maintainers;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
