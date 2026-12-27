{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "arkpandora";
  version = "2.04";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    urls = [
      "http://distcache.FreeBSD.org/ports-distfiles/ttf-arkpandora-${finalAttrs.version}.tgz"
      "ftp://ftp.FreeBSD.org/pub/FreeBSD/ports/distfiles/ttf-arkpandora-${finalAttrs.version}.tgz"
      "http://www.users.bigpond.net.au/gavindi/ttf-arkpandora-${finalAttrs.version}.tgz"
    ];
    hash = "sha256-ofyVPJjQD8w+8WgETF2UcJlfbSsKQgBsH3ob+yjvrpo=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Font, metrically identical to Arial and Times New Roman";
    license = lib.licenses.bitstreamVera;
  };
})
