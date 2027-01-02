{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  highscore-mupen64plus-core,
  libGL,
  vulkan-headers,
  vulkan-loader,
  libhighscore,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-mupen64plus-video-parallel";
  version = "0-unstable-2026-07-29";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "parallel-rdp";
    rev = "2cdcce76c3cbdf76997f7dc5e5d0e0a98993f5fa";
    hash = "sha256-281V4szO89N7GtdAm8jwhtkq4507qmvaYwE+rnrI7BA=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    highscore-mupen64plus-core
    libGL
    vulkan-headers
    vulkan-loader
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "ParaLLEl-RDP with mupen64plus-highscore modifications";
    homepage = "https://github.com/highscore-emu/parallel-rdp";
    license = lib.licenses.mit;
    inherit (libhighscore.meta) maintainers;
    inherit (highscore-mupen64plus-core.meta) platforms;
  };
})
