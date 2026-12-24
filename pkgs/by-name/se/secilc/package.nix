{
  lib,
  stdenv,
  fetchurl,
  libsepol,
  xmlto,
  docbook_xml_dtd_42,
  docbook-xsl-nons,
  findXMLCatalogs,
  checkpolicy,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "secilc";
  version = "3.12.1";
  inherit (libsepol) se_url;

  src = fetchurl {
    url = "${finalAttrs.se_url}/v${finalAttrs.version}/secilc-${finalAttrs.version}.tar.gz";
    hash = "sha256-qdLssOHGUaavGMPDVlmowDCnIn4QqM/o14rJljEYI9E=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    xmlto
    docbook_xml_dtd_42
    docbook-xsl-nons
    findXMLCatalogs
  ];

  buildInputs = [ libsepol ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
  ];

  enableParallelBuilding = true;

  doCheck = true;
  checkTarget = "test";
  nativeCheckInputs = [ checkpolicy ];

  meta = {
    description = "SELinux Common Intermediate Language (CIL) compiler";
    homepage = "https://github.com/SELinuxProject/selinux";
    changelog = "https://github.com/SELinuxProject/selinux/releases/tag/${finalAttrs.version}";
    license = lib.licenses.bsd2;
    inherit (libsepol.meta) maintainers platforms;
    mainProgram = "secilc";
  };
})
