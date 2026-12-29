{
  ctags,
  fetchurl,
  lib,
  libressl,
  ncurses,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "catgirl";
  version = "2.2a";

  src = fetchurl {
    url = "https://git.causal.agency/catgirl/snapshot/${finalAttrs.pname}-${finalAttrs.version}.tar.gz";
    hash = "sha256-xtdgqu4TTgUlht73qRA1Q/coH95lMfvLQQhkcHlCl8I=";
  };

  # catgirl's configure script uses pkg-config --variable exec_prefix openssl
  # to discover the install location of the libressl(1) utility. exec_prefix
  # is the "out" output of libressl in our case (where the libraries are
  # installed), so we need to fix this up.
  postConfigure = ''
    substituteInPlace config.mk --replace-fail \
      "$($PKG_CONFIG --variable exec_prefix libressl)" \
      "${lib.getBin libressl}"
  '';

  nativeBuildInputs = [
    ctags
    pkg-config
  ];
  buildInputs = [
    libressl
    ncurses
  ];
  strictDeps = true;

  enableParallelBuilding = true;

  meta = {
    homepage = "https://git.causal.agency/catgirl/about/";
    description = "TLS-only terminal IRC client";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    mainProgram = "catgirl";
    maintainers = with lib.maintainers; [ xfnw ];
  };
})
