{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gyre-fonts";
  version = "2.609";

  src = fetchzip {
    url = "https://www.gust.org.pl/projects/e-foundry/tex-gyre/whole/tex_gyre-otf-${
      lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version
    }-31_03_2026.zip";
    stripRoot = false;
    hash = "sha256-HptoQLWzzxinHL2DbO8dPealzCB/nvfCsXI9GXKKZso=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "OpenType fonts from the Gyre project, suitable for use with (La)TeX";
    longDescription = ''
      The Gyre project started in 2006, and will
      eventually include enhanced releases of all 35 freely available
      PostScript fonts distributed with Ghostscript v4.00.  These are
      being converted to OpenType and extended with diacritical marks
      covering all modern European languages and then some
    '';
    homepage = "https://www.gust.org.pl/projects/e-foundry/tex-gyre/index_html#Readings";
    license = lib.licenses.lppl13c;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.kamadorueda ];
  };
})
