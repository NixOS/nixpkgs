{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  which,
  highscore-mupen64plus-core,
  libhighscore,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "highscore-mupen64plus-rsp-hle";
  version = "0-unstable-2026-11-10";

  src = fetchFromGitHub {
    owner = "mupen64plus";
    repo = "mupen64plus-rsp-hle";
    rev = "4cdc3051efbae9cd615f5fea37c62e5ab15a1ded";
    hash = "sha256-4uI+y2WGtky3D+T9mEGBHhlMX1lQ739EtJbyIq6FZK4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    which
  ];

  makeFlags = [
    "--directory=projects/unix"
    "HOST_CPU=${stdenv.hostPlatform.parsed.cpu.name}"
    "PREFIX=${placeholder "out"}"
    "APIDIR=${highscore-mupen64plus-core}/include/mupen64plus"
  ];

  buildFlags = [ "all" ];

  enableParallelBuilding = true;

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Mupen64Plus HLE RSP plugin built for Highscore";
    homepage = "https://github.com/mupen64plus/mupen64plus-rsp-hle";
    license = lib.licenses.gpl2Plus;
    inherit (libhighscore.meta) maintainers;
    inherit (highscore-mupen64plus-core.meta) platforms;
  };
}
