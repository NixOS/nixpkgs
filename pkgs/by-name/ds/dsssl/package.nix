{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "dsssl";
  version = "1.79";

  src = fetchurl {
    url = "https://downloads.sourceforge.net/project/docbook/docbook-dsssl/${finalAttrs.version}/docbook-dsssl-${finalAttrs.version}.tar.bz2";
    hash = "sha256-LzKeEgvunvQvvddN3WDgXkl4bFp5U6D/TGgK5r3w4rw=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    dst=$out/share/sgml/docbook/dsssl-stylesheets
    mkdir -p "$dst"
    cp -r catalog common contrib dtds frames html images lib olink print "$dst/"
    cp -r VERSION "$dst/" 2>/dev/null || true

    runHook postInstall
  '';

  __structuredAttrs = true;

  strictDeps = true;

  meta = {
    description = "DSSSL stylesheets for DocBook";
    homepage = "https://github.com/docbook/wiki/wiki/DocBookDssslStylesheets";
    downloadPage = "https://downloads.sourceforge.net/project/docbook/docbook-dsssl/";
    license = {
      fullName = "DocBook DSSSL Stylesheet License";
      url = "https://github.com/docbook/wiki/wiki/DocBookDssslStylesheets";
      free = true;
      redistributable = true;
    };
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ guelakais ];
  };
})
