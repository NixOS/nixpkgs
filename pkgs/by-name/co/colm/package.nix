{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  gcc,
  asciidoc,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "colm";
  version = "0.13.0.7";

  src = fetchurl {
    url = "https://www.colm.net/files/colm/colm-${finalAttrs.version}.tar.gz";
    hash = "sha256-5D+jKK12cvSFhIv09ArkmKGSXOUZny2U5IKOE2KO5jg=";
  };

  patches = [ ./cross-compile.patch ];

  nativeBuildInputs = [
    makeWrapper
    asciidoc
    autoreconfHook
  ];

  env = lib.optionalAttrs stdenv.cc.isGNU {
    NIX_CFLAGS_COMPILE = "-Wno-error=int-conversion";
  };

  doCheck = true;

  strictDeps = true;
  __structuredAttrs = true;

  postInstall = ''
    wrapProgram $out/bin/colm \
      --prefix PATH ":" ${gcc}/bin
  '';

  meta = {
    description = "Programming language for the analysis and transformation of computer languages";
    mainProgram = "colm";
    homepage = "http://www.colm.net/open-source/colm";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ pSub ];
  };
})
