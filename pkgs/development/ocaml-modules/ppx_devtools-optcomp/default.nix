{
  lib,
  fetchurl,
  buildDunePackage,
  ppxlib,
}:

buildDunePackage (finalAttrs: {
  pname = "ppx_devtools-optcomp";
  version = "0.1";

  minimalOCamlVersion = "4.11";

  src = fetchurl {
    url = "https://github.com/ocsigen/ppx_devtools/releases/download/${finalAttrs.version}/ppx_devtools-${finalAttrs.version}.tbz";
    hash = "sha256-Rq1OYqIT48CFLALNHMGC2I7ImvooSkWkMWz7P/wLy5w=";
  };

  propagatedBuildInputs = [ ppxlib ];

  meta = {
    description = "Lightweight ppx for conditional compilation";
    license = with lib.licenses; WITH lgpl21Plus ocamlLgplLinkingException;
    homepage = "https://github.com/ocsigen/ppx_devtools/";
    maintainers = [ lib.maintainers.vbgl ];
  };

})
