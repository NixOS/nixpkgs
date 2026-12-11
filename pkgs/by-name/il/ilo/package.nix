{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
  gitUpdater,
  doxygen,
  texliveBasic,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ilo";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.0.2";
=======
<<<<<<< HEAD
  version = "2.0.2";
=======
  version = "2.0.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.0.3";
=======
  version = "2.0.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Fraunhofer-IIS";
    repo = "ilo";
    tag = "r${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-az7fnZG8js+vGVtECcwcHu2JuvME1vJoQlKbkAwgO9w=";
=======
<<<<<<< HEAD
    hash = "sha256-az7fnZG8js+vGVtECcwcHu2JuvME1vJoQlKbkAwgO9w=";
=======
    hash = "sha256-nHf+wgcj0kmELY+6yayCdmDacvq6zfW7YnDMP0eplhM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-nHf+wgcj0kmELY+6yayCdmDacvq6zfW7YnDMP0eplhM=";
=======
    hash = "sha256-az7fnZG8js+vGVtECcwcHu2JuvME1vJoQlKbkAwgO9w=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  __structuredAttrs = true;
  strictDeps = true;

  patches = [
    # https://github.com/Fraunhofer-IIS/ilo/pull/2
    ./pkg-config.patch
    # https://github.com/Fraunhofer-IIS/ilo/pull/1
    ./install-doc.patch
  ];

  nativeBuildInputs = [
    cmake
    doxygen
    writableTmpDirAsHomeHook
    (texliveBasic.withPackages (ps: [
      ps.float
      ps.varwidth
      ps.xcolor
      ps.xltabular
      ps.ltablex
      ps.tabularray
      ps.ninecolors
      ps.fancyvrb
      ps.multirow
      ps.hanging
      ps.adjustbox
      ps.stackengine
      ps.enumitem
      ps.alphalph
      ps.ulem
      ps.wasysym
      ps.changepage
      ps.tocloft
      ps.newunicodechar
      ps.caption
      ps.etoc
      ps.helvetic
      ps.wasy
      ps.courier
    ]))
  ];

  cmakeFlags = [
    (lib.cmakeBool "ilo_BUILD_DOC" true)
  ];

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  passthru = {
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
    updateScript = gitUpdater { rev-prefix = "r"; };
  };

  meta = {
    description = "Collection of helpful datatypes and algorithms for MPEG-H software";
    homepage = "https://github.com/Fraunhofer-IIS/ilo";
    license = lib.licenses.fraunhofer-fdk-mpeg-h;
    maintainers = [ lib.maintainers.jopejoe1 ];
    pkgConfigModules = [ "ilo" ];
  };
})
