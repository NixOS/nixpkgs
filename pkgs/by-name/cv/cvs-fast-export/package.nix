{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  asciidoc,
  docbook_xml_dtd_45,
  docbook-xsl-nons,
  coreutils,
  cvs,
  diffutils,
  findutils,
  git,
  python3,
  rsync,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cvs-fast-export";
  version = "1.63";

  src = fetchurl {
    url = "http://www.catb.org/~esr/cvs-fast-export/cvs-fast-export-${finalAttrs.version}.tar.gz";
    hash = "sha256-YZF2QebWbvn/N9pLpccudZsFHzocJp/3M0Gx9p7fQ5Y=";
  };

  strictDeps = true;
  nativeBuildInputs = [
    makeWrapper
    asciidoc
  ];
  buildInputs = [ python3 ];

  postPatch = ''
    patchShebangs .
  '';

  makeFlags = [
    "XML_CATALOG_FILES=${docbook_xml_dtd_45}/xml/dtd/docbook/catalog.xml ${docbook-xsl-nons}/xml/xsl/docbook/catalog.xml"
    "LIBS="
    "prefix=$(out)"
  ];

  env = lib.optionalAttrs stdenv.cc.isClang {
    NIX_CFLAGS_COMPILE = "-Wno-implicit-function-declaration";
  };

  postInstall = ''
    wrapProgram $out/bin/cvssync --prefix PATH : ${lib.makeBinPath [ rsync ]}
    wrapProgram $out/bin/cvsconvert --prefix PATH : $out/bin:${
      lib.makeBinPath [
        coreutils
        cvs
        diffutils
        findutils
        git
      ]
    }
  '';

  __structuredAttrs = true;

  meta = {
    description = "Export an RCS or CVS history as a fast-import stream";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ dfoxfranke ];
    homepage = "http://www.catb.org/esr/cvs-fast-export/";
    platforms = lib.platforms.unix;
  };
})
