{
  installFonts,
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "kochi-substitute";
  version = "20030809";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "mirror://debian/pool/main/t/ttf-kochi/ttf-kochi-gothic_${finalAttrs.version}-15_all.deb";
    hash = "sha256-biMRzY6ICpMo5NPu80ocHwJPyH+6Dc4Xeg4VhKc2D+o=";
  };

  src2 = fetchurl {
    url = "mirror://debian/pool/main/t/ttf-kochi/ttf-kochi-mincho_${finalAttrs.version}-15_all.deb";
    sha256 = "sha256-kc5smTo6D3fthdt29izhhjK0wMvY+GRnY1mheuXm+jw=";
  };

  nativeBuildInputs = [
    installFonts
    dpkg
  ];

  unpackCmd = ''
    dpkg-deb --fsys-tarfile $src | tar xf - ./usr/share/fonts/truetype/kochi/kochi-gothic-subst.ttf
    dpkg-deb --fsys-tarfile $src2 | tar xf - ./usr/share/fonts/truetype/kochi/kochi-mincho-subst.ttf
  '';

  outputHashAlgo = "sha256";
  outputHashMode = "recursive";
  outputHash = "sha256-vjXk9o1cK/9TVOTryoneJvHXDuBRla+l4IFdG4rLDII=";

  meta = {
    description = "Japanese font, a free replacement for MS Gothic and MS Mincho";
    longDescription = ''
      Kochi Gothic and Kochi Mincho were developed as free replacements for the
      MS Gothic and MS Mincho fonts from Microsoft. These are the Debian
      versions of the fonts, which remove some non-free glyphs that were added
      from the naga10 font.
    '';
    license = lib.licenses.wadalab;
    maintainers = [ ];
  };
})
