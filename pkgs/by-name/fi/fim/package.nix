{
  stdenv,
  fetchurl,
  autoconf,
  automake,
  pkg-config,
  lib,
  perl,
  flex,
  bison,
  readline,
  libexif,
  bash,
  buildPackages,
  # SDL depends on Qt, which doesn't cross-compile
  x11Support ? (stdenv.buildPlatform.canExecute stdenv.hostPlatform),
  SDL,
  svgSupport ? true,
  inkscape,
  asciiArtSupport ? true,
  aalib,
  gifSupport ? true,
  giflib,
  tiffSupport ? true,
  libtiff,
  jpegSupport ? true,
  libjpeg,
  pngSupport ? true,
  libpng,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fim";
  version = "0.8.1";

  src = fetchurl {
    url = "mirror://savannah/fbi-improved/fim-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-QwYGaUzCcQZbdWlff3YVrokZBS8U3+shpqI/IlKBDM4=";
  };

  postPatch = ''
    patchShebangs --build doc/vim2html.pl

    # build tools with a build compiler
    substituteInPlace doc/Makefile.in src/Makefile.in \
      --replace-fail '$(CC) $(CFLAGS) $(CPPFLAGS) $(LDFLAGS) -o $@ $<' \
        '${lib.getExe buildPackages.stdenv.cc} -o $@ $<'
  '';

  nativeBuildInputs = [
    autoconf
    automake
    bison
    flex
    perl
    pkg-config
  ];

  buildInputs = [
    flex
    readline
    libexif
    bash
  ]
  ++ lib.optional x11Support SDL
  ++ lib.optional svgSupport inkscape
  ++ lib.optional asciiArtSupport aalib
  ++ lib.optional gifSupport giflib
  ++ lib.optional tiffSupport libtiff
  ++ lib.optional jpegSupport libjpeg
  ++ lib.optional pngSupport libpng;

  configureFlags = [
    # mmap works on all relevant platforms
    "ac_cv_func_mmap_fixed_mapped=yes"
    # system regexp works on all relevant platforms
    "fim_cv_regex_broken=no"
  ];

  env.LIBAA_CONFIG = lib.getExe' (lib.getDev aalib) "aalib-config";
  env.LIBPNG_CONFIG = lib.getExe' (lib.getDev libpng) "libpng-config";
  env.NIX_CFLAGS_COMPILE = lib.optionalString x11Support "-lSDL";

  meta = {
    description = "Lightweight, highly customizable and scriptable image viewer";
    longDescription = ''
      FIM (Fbi IMproved) is a lightweight, console based image viewer that aims
      to be a highly customizable and scriptable for users who are comfortable
      with software like the VIM text editor or the Mutt mail user agent.
    '';
    homepage = "https://www.nongnu.org/fbi-improved/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ Holiu618 ];
  };
})
