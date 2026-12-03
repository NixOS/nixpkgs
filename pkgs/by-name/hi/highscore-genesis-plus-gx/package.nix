{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  libhighscore,
  flac,
  libchdr,
  libvorbis,
  zlib,
  zstd,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-genesis-plus-gx";
  version = "0-unstable-2026-11-16";

  src = fetchFromGitHub {
    owner = "highscore-emu";
    repo = "Genesis-Plus-GX";
    rev = "633b735bd52fb6d9cef4c146dc8fee3bcbab2454";
    hash = "sha256-5czhWPmbb84ZNRLakq//kj1RjY3tCdksI6Gp3XmhW1s=";
  };

  sourceRoot = "${finalAttrs.src.name}/highscore";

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
    flac
    libchdr
    libvorbis
    zlib
    zstd
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Port of Genesis Plus GX to Highscore";
    homepage = "https://github.com/highscore-emu/Genesis-Plus-GX";
    license = lib.licenses.unfreeRedistributable; # Non-commercial
    inherit (libhighscore.meta) maintainers platforms;
  };
})
