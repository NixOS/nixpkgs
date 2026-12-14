{
  lib,
  boost,
  clucene-core_2,
  cmake,
  docbook_xml_dtd_45,
  docbook_xsl_ns,
  fetchFromGitHub,
  gettext,
  libxslt,
  perlPackages,
  pkg-config,
  qt6,
  stdenv,
  sword,
  fetchpatch,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bibletime";
  version = "3.2.0";

  src = fetchFromGitHub {
    owner = "bibletime";
    repo = "bibletime";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UYR+7yGe3skNsqRbZNpwnOVHvFjmViVvm40hdHZeTXk=";
  };

  patches = [
    (fetchpatch {
      url = "http://github.com/bibletime/bibletime/commit/378c83d1fec533a04976b055cf11f2707384f269.patch";
      hash = "sha256-BPqPZqcJSRdCFf/vkqNjD7QvHgtIAeGdtZ+mQtIn71Y=";
    })
    (fetchpatch {
      url = "https://github.com/bibletime/bibletime/commit/237910463609a08b6b5795b74d9217c7acb63d9b.patch";
      hash = "sha256-TT8Ue3u3LKHiYuKt8cfFDeRSZtOnl7xtv1vScQLh300=";
    })
  ];

  nativeBuildInputs = [
    cmake
    docbook_xml_dtd_45
    gettext
    libxslt
    pkg-config
    qt6.wrapQtAppsHook
    perlPackages.Po4a
  ];

  buildInputs = [
    boost
    clucene-core_2
    qt6.qtbase
    qt6.qtsvg
    qt6.qttools
    qt6.qtspeech
    sword
  ];

  preConfigure = ''
    export CLUCENE_HOME=${clucene-core_2};
    export SWORD_HOME=${sword};
  '';

  cmakeFlags = [
    (lib.cmakeBool "BUILD_HOWTO_PDF" false)
    (lib.cmakeBool "BUILD_HANDBOOK_PDF" false)
    (lib.cmakeFeature "BT_DOCBOOK_XSL_HTML_CHUNK_XSL" "${docbook_xsl_ns}/share/xml/docbook-xsl-ns/html/chunk.xsl")
    (lib.cmakeFeature "BT_DOCBOOK_XSL_PDF_DOCBOOK_XSL" "${docbook_xsl_ns}/share/xml/docbook-xsl-ns/html/chunk.xsl")
  ];

  strictDeps = true;

  meta = {
    homepage = "http://www.bibletime.info/";
    description = "Powerful cross platform Bible study tool";
    license = lib.licenses.gpl2Plus;
    mainProgram = "bibletime";
    maintainers = [ lib.maintainers.skohtv ];
    platforms = lib.platforms.linux;
  };
})
