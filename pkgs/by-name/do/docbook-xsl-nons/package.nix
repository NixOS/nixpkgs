{
  lib,
  stdenv,
  replaceVars,
  fetchurl,
  fetchpatch,
  findXMLCatalogs,
  writeShellScriptBin,
  ruby,
  perl,
  withManOptDedupPatch ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "docbook-xsl-nons";
  version = "1.79.2";

  src = fetchurl {
    url = "https://github.com/docbook/xslt10-stylesheets/releases/download/release/${finalAttrs.version}/docbook-xsl-nons-${finalAttrs.version}.tar.bz2";
    hash = "sha256-7oueygt6j4kHWDKi2nU0vOjFR4/I/CZ29RLV2H2DIQI=";
  };

  patches = [
    # Prevent a potential stack overflow
    # https://github.com/docbook/xslt10-stylesheets/pull/37
    (fetchpatch {
      url = "https://src.fedoraproject.org/rpms/docbook-style-xsl/raw/e3ae7a97ed1d185594dd35954e1a02196afb205a/f/docbook-style-xsl-non-recursive-string-subst.patch";
      hash = "sha256-I8aqrTR5rCofFuzDlvPW1Kwa6y/R/N8nXJXzO8uTMlM=";
      stripLen = "1";
    })

    # Fix reproducibility by respecting generate.consistent.ids in indexes
    # https://github.com/docbook/xslt10-stylesheets/pull/88
    # https://sourceforge.net/p/docbook/bugs/1385/
    (fetchpatch {
      url = "https://github.com/docbook/xslt10-stylesheets/commit/07631601e6602bc49b8eac3aab9d2b35968d3e7a.patch";
      hash = "sha256-A89dikDVDJGXZ702nq3MbVBfYEChaWk1bp59aDKD7kU=";
      stripLen = "1";
    })

    # Add legacy sourceforge.net URIs to the catalog
    (replaceVars ./catalog-legacy-uris.patch {
      inherit (finalAttrs) version;
    })
  ]
  ++ lib.optionals withManOptDedupPatch [
    # Fixes https://github.com/NixOS/nixpkgs/issues/166304
    # https://github.com/docbook/xslt10-stylesheets/pull/241
    ./fix-man-options-duplication.patch
  ];

  propagatedBuildInputs = [ findXMLCatalogs ];

  strictDeps = true;

  dontBuild = true;

  installPhase = ''
    dst=$out/share/xml/docbook-xsl-nons
    mkdir -p $dst
    rm -rf RELEASE* README* INSTALL TODO NEWS* BUGS install.sh tools Makefile tests extensions webhelp
    mv * $dst/

    # Backwards compatibility. Will remove eventually.
    mkdir -p $out/xml/xsl
    ln -s $dst $out/xml/xsl/docbook

    # More backwards compatibility
    ln -s $dst $out/share/xml/docbook-xsl
  '';

  preFixup = ''
    # Don't pull in large dependencies for scripts, but also don't leave them impurely executable
    # Requires ruby, included in passthru instead
    chmod a-x $out/share/xml/docbook-xsl-nons/epub/bin/dbtoepub
    # Requires perl, included in passthru instead
    chmod a-x $out/share/xml/docbook-xsl-nons/fo/pdf2index
  '';

  passthru = {
    dbtoepub = writeShellScriptBin "dbtoepub" ''
      exec -a dbtoepub ${lib.getExe ruby} ${finalAttrs.finalPackage}/share/xml/docbook-xsl-nons/epub/bin/dbtoepub "$@"
    '';
    pdf2index = writeShellScriptBin "pdf2index" ''
      exec -a pdf2index ${lib.getExe perl} ${finalAttrs.finalPackage}/share/xml/docbook-xsl-nons/fo/pdf2index "$@"
    '';
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/docbook/wiki/wiki/DocBookXslStylesheets";
    description = "XSL stylesheets for transforming DocBook documents into HTML and various other formats";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.all;
  };
})
