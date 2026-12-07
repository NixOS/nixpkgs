{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  meson,
  ninja,
  pkg-config,
  aml,
  ffmpeg,
  gnutls,
  libdrm,
  libjpeg_turbo,
  libgbm,
  nettle_4,
  pixman,
  zlib,
  python3,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "neatvnc";
  version = "1.0.4";

  src = fetchFromGitHub {
    owner = "any1";
    repo = "neatvnc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-705anCyw/hta7pLNPPCGj0D706OqkiebBU1i5oYMFjs=";
  };

  patches = [
    (fetchpatch {
      url = "https://src.fedoraproject.org/rpms/neatvnc/raw/b77378779ca6833f9d5723e79ce3cf627bdf015a/f/0001-Use-nettle-hogweed-version-4.patch";
      hash = "sha256-X6n2hjUOhT8ChVVPwvx+AVlwFdfcqWR7gmcnhRcwlfo=";
    })
  ];

  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    aml
    ffmpeg
    gnutls
    libdrm
    libjpeg_turbo
    libgbm
    nettle_4
    pixman
    zlib
  ];

  nativeCheckInputs = [
    python3
    openssl
  ];

  mesonFlags = [
    (lib.mesonBool "tests" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  __structuredAttrs = true;

  meta = {
    description = "VNC server library";
    longDescription = ''
      This is a liberally licensed VNC server library that's intended to be
      fast and neat. Goals:
      - Speed
      - Clean interface
      - Interoperability with the Freedesktop.org ecosystem
    '';
    homepage = "https://github.com/any1/neatvnc";
    changelog = "https://github.com/any1/neatvnc/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.isc;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
