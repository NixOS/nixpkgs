{
  stdenv,
  file,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  bison,
  flex,
  pkg-config,
  pythonSupport ? false,
  swig ? null,
  python ? null,
  enableDocs ? false,
  doxygen,
  graphviz,
  mscgen,
  asciidoc,
  source-highlight,
  python3Packages,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libnl";
  version = "3.12.0";

  src = fetchFromGitHub {
    repo = "libnl";
    owner = "thom311";
    tag = "libnl${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-K77WamOf+/3PNXe/hI+OYg0EBgBqvDfNDamXYXcK7P8=";
  };

  outputs = [
    "bin"
    "dev"
    "out"
    "man"
  ]
  ++ lib.optional pythonSupport "py"
  ++ lib.optional enableDocs "doc";

  enableParallelBuilding = true;

  strictDeps = true;
  __structuredAttrs = true;

  configureFlags = [ (lib.enableFeature enableDocs "doc") ];

  nativeBuildInputs = [
    autoreconfHook
    bison
    flex
    pkg-config
    file
  ]
  ++ lib.optionals pythonSupport [
    swig
  ]
  ++ lib.optionals enableDocs [
    doxygen
    graphviz
    mscgen
    asciidoc
    source-highlight
    python3Packages.pygments
  ];

  postBuild = lib.optionalString pythonSupport ''
    cd python
    ${python.pythonOnBuildForHost.interpreter} setup.py install --prefix=../pythonlib
    cd -
  '';

  postInstall = lib.optionalString enableDocs ''
    patchShebangs doc
    # See tools/build_release.sh
    make -C doc
    make -C doc gendoc
    make -C doc dist
    mkdir -p $doc/share/doc/libnl
    cp doc/libnl-doc-${finalAttrs.version}.tar.gz $doc/share/doc/libnl
  '';

  postFixup = lib.optionalString pythonSupport ''
    mv "pythonlib/" "$py"
  '';

  passthru = {
    inherit pythonSupport;
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = {
    homepage = "http://www.infradead.org/~tgr/libnl/";
    description = "Linux Netlink interface library suite";
    license = lib.licenses.lgpl21;
    maintainers = with lib.maintainers; [ fpletz ];
    platforms = lib.platforms.linux;
    pkgConfigModules = [
      "libnl-3.0"
      "libnl-cli-3.0"
      "libnl-genl-3.0"
      "libnl-idiag-3.0"
      "libnl-nf-3.0"
      "libnl-route-3.0"
      "libnl-xfrm-3.0"
    ];
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "libnl_project" finalAttrs.version;
  };
})
