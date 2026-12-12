{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  bashNonInteractive,
  expat,
  freetype,
  glib,
  imagemagick,
  libjpeg,
  libpng,
  libxml2,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libwmf";
  version = "0.2.16";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "caolanm";
    repo = "libwmf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cQY0DFG+S35G7vblbBxWMTWFp8WqnpNSvjohQSLzijU=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of libwmf-config and libwmf-fontmap
    zlib
    imagemagick
    libpng
    glib
    freetype
    libjpeg
    libxml2
    expat
  ];
  enableParallelBuilding = true;

  meta = {
    changelog = "https://github.com/caolanm/libwmf/blob/${finalAttrs.src.tag}/ChangeLog";
    description = "WMF library from wvWare";
    homepage = "https://wvware.sourceforge.net/libwmf.html";
    downloadPage = "https://github.com/caolanm/libwmf/releases";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
})
