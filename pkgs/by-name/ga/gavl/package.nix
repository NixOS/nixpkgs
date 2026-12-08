{
  autoreconfHook,
  doxygen,
  fetchFromGitHub,
  fetchpatch,
  gnutls,
  lib,
  libdrm,
  libGL,
  libGLU,
  libpng,
  nettle_4,
  pkg-config,
  stdenv,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gavl";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "bplaum";
    repo = "gavl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nvgBsUiSF6+voMzo5XRWHig2Iq8DD2hVV5hWodGxgQo=";
  };

  patches = [
    (fetchpatch {
      # nettle 4 compat
      url = "https://github.com/bplaum/gavl/commit/0d2fb32914be97da389be4b693de036fd0da5b1b.patch";
      hash = "sha256-ILs/CX8UdOyJeFJKx9LFQFFnrtXliU7bGHQHq3kU/2E=";
    })
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    doxygen
    pkg-config
  ];

  buildInputs = [
    gnutls
    libdrm
    libGL
    libGLU
    libpng
    nettle_4
    zlib
  ];

  meta = {
    description = "Low level library for handling uncompressed audio and video data";
    homepage = "https://github.com/bplaum/gavl";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      nick-linux
    ];
    platforms = lib.platforms.linux;
  };
})
