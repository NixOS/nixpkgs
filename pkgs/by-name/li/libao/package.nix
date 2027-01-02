{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  autoreconfHook,
  pkg-config,
  libpulseaudio,
  alsa-lib,
  libcap,
  usePulseAudio ? lib.meta.availableOn stdenv.hostPlatform libpulseaudio,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.2.2";
  pname = "libao";

  # the github mirror is more up to date than downloads.xiph.org
  src = fetchFromGitHub {
    owner = "xiph";
    repo = "libao";
    tag = finalAttrs.version;
    hash = "sha256-BfdNouhjJ8IzdZHm8k12erx1d6lvr+2dZrDNxDSZb2s=";
  };

  patches = [
    # add header time.h for nanosecond
    (fetchpatch {
      name = "nanosecond-header.patch";
      url = "https://github.com/xiph/libao/commit/1f998f5d6d77674dad01b181811638578ad68242.patch";
      hash = "sha256-cvlyhQq1YS4pVya44LfsKD1R6iSOONsHJGRbP5LlanQ=";
    })
  ];

  configureFlags = [
    "--disable-broken-oss"
    "--enable-alsa-mmap"
  ];

  outputs = [
    "out"
    "dev"
    "man"
    "doc"
  ];

  buildInputs =
    [ ]
    ++ lib.optional usePulseAudio libpulseaudio
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      alsa-lib
      libcap
    ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  __structuredAttrs = true;
  strictDeps = true;

  enableParallelBuilding = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    longDescription = ''
      Libao is Xiph.org's cross-platform audio library that allows
      programs to output audio using a simple API on a wide variety of
      platforms.
    '';
    homepage = "https://xiph.org/ao/";
    license = lib.licenses.gpl2;
    maintainers = [ ];
    platforms = with lib.platforms; unix;
    pkgConfigModules = [ "ao" ];
  };
})
