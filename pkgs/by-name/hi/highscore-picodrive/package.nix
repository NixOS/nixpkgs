{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libhighscore,
  libchdr,
  libvorbis,
  zlib,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-picodrive";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "picodrive";
    rev = "9fd2733c8bba7038ce4580d40f4bc24790bce87d";
    hash = "sha256-pCaCDkjU/GapgT+uBzeBflMA2MyASzvY5h/Y9D2PkBE=";
    fetchSubmodules = true;
  };

  sourceRoot = "${finalAttrs.src.name}/platform/highscore";

  postPatch = ''
    substituteInPlace meson.build \
      --replace-fail "run_command('git', 'describe', '--always', '--dirty', '--match', ''', check: false).stdout().strip()" \
        "'${finalAttrs.src.rev}'"
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libhighscore
    libchdr
    libvorbis
    zlib
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Port of PicoDrive to Highscore";
    homepage = "https://github.com/highscore-emu/picodrive";
    license = lib.licenses.unfreeRedistributable; # Non-commercial
    inherit (libhighscore.meta) maintainers platforms;
  };
})
