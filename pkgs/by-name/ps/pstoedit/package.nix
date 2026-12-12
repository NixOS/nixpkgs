{
  stdenv,
  fetchFromGitHub,
  pkg-config,
  lib,
  zlib,
  ghostscript,
  imagemagick,
  plotutils,
  gd,
  libjpeg,
  libwebp,
  libiconv,
  makeWrapper,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pstoedit";
  version = "4.3";

  src = fetchFromGitHub {
    owner = "woglu";
    repo = "pstoedit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wodTvVbsouSjH5JDJ2ELlq5p7HRfNwN457gb6tRAkBg=";
  };

  # drvsvg.cpp's POSIX guard misses Darwin, so it falls through to the Windows-only <io.h>
  patches = [ ./drvsvg-darwin.patch ];

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    autoreconfHook
    imagemagick # Magick++-config, which configure calls by name
  ];

  env.LANG = "C";

  # https://github.com/woglu/pstoedit/issues/7
  preConfigure = ''
    touch doc/pstoedit.1 doc/pstoedit.pdf doc/pstoedit.htm
  '';

  # Compiled-in name of the Ghostscript executable, which the wrapper puts on PATH
  configureFlags = [ "GS=gs" ];

  # https://github.com/woglu/pstoedit/blob/v4.3/.github/workflows/c-cpp.yml#L21
  appendConfigureFlags = [
    "--disable-check_for_gs"
    "--enable-docs=no"
  ];

  buildInputs = [
    zlib
    ghostscript
    imagemagick
    plotutils
    gd
    libjpeg
    libwebp
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  postInstall = ''
    make clean
    sh rm_generated.sh
    wrapProgram $out/bin/pstoedit \
      --prefix PATH : ${lib.makeBinPath [ ghostscript ]}
  '';

  meta = {
    description = "Translates PostScript and PDF graphics into other vector formats";
    homepage = "https://github.com/woglu/pstoedit";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    mainProgram = "pstoedit";
  };
})
