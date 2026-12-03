{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  highscore-mupen64plus-core,
  libhighscore,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-mupen64plus-rsp-parallel";
  version = "0-unstable-2026-05-13";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "parallel-rsp";
    rev = "7d06b0da428f39131ef3350d0e1f1f223cb15dc0";
    hash = "sha256-5Fxs1f9bl2uIahX2ToGILZe2Hu7iewLSND6ntuySd7A=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    highscore-mupen64plus-core
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "ParaLLEl-RSP with mupen64plus-highscore patches";
    homepage = "https://github.com/highscore-emu/parallel-rsp";
    license = lib.licenses.mit;
    inherit (libhighscore.meta) maintainers;
    inherit (highscore-mupen64plus-core.meta) platforms;
  };
})
