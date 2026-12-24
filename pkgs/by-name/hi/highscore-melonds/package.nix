{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libhighscore,
  enet,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "highscore-melonds";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "melonDS";
    rev = "8e2895b0f5acd2a20ead373592816452e2ee0e54";
    hash = "sha256-pZ7JhoYXqJju+y3FC3cYwyP0jT9NnJ0V5hmyXCkPgqE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    libhighscore
    enet
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_QT_SDL" false)
    (lib.cmakeBool "ENABLE_GDBSTUB" false)
    (lib.cmakeBool "BUILD_HIGHSCORE" true)
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Port of melonDS to Highscore";
    homepage = "https://github.com/highscore-emu/melonDS";
    license = lib.licenses.gpl3Plus;
    inherit (libhighscore.meta) maintainers platforms;
  };
}
