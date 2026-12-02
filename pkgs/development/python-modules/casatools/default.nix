{
  lib,
  buildPythonPackage,
  fetchgit,
  fetchurl,
  common-updater-scripts,
  curl,
  gnugrep,
  gnused,
  writeShellScript,
  cmake,
  pkg-config,
  swig,
  flex,
  bison,
  gfortran,
  jdk,
  setuptools,
  numpy,
  casaconfig,
  casacpp,
  xercesc,
  grpc,
  readline,
}:
buildPythonPackage (finalAttrs: {
  pname = "casatools";
  version = "6.7.6.14";
  pyproject = true;

  src = fetchgit {
    url = "https://open-bitbucket.nrao.edu/scm/casa/casa6.git";
    rev = "refs/tags/${finalAttrs.version}";
    hash = "sha256-ZMcowd7EqP5CO6JNbvbOZ3X9boPKKMUwRL2RBCHTo34=";
    fetchSubmodules = false;
  };

  sourceRoot = "${finalAttrs.src.name}/casatools";

  patches = [
    # std::accumulate passes the accumulator as an rvalue since C++20
    ./Fix-std-accumulate-lambdas-for-C++20.patch
    # Fix darwin (libc++) build
    #   error: invalid operands to binary expression ('casac::counting_iterator<int>' and 'casac::counting_iterator<int>')
    ./Fix-counting_iterator-equality-with-libcxx.patch
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    swig
    flex
    bison
    gfortran
    jdk
    grpc
  ];

  build-system = [
    setuptools
    numpy
  ];

  dontConfigure = true;

  buildInputs = [
    casacpp
    xercesc
    readline
  ];

  dependencies = [
    numpy
    casaconfig
  ];

  jarName = "xml-casa-assembly-1.88.jar";

  xml_jar = fetchurl {
    url = "http://casa.nrao.edu/download/devel/xml-casa/java/${finalAttrs.jarName}";
    hash = "sha256-UJCiXLXAe7Prm1qGXJ9jbuZcgKhPTSrU8qnf4C5Goxs="; # xml-jar
  };

  postPatch = ''
    mkdir -p scripts/java
    cp ${finalAttrs.xml_jar} scripts/java/${finalAttrs.jarName}
    echo "${finalAttrs.version} ${finalAttrs.version}" > version.txt
    sed -i 's/def compute_version():/def compute_version():\n    return "${finalAttrs.version}"\ndef _compute_version_orig():/' setup.py

    # casacpp's protobuf/grpc headers pull in abseil, which requires C++20
    substituteInPlace src/code/CMakeLists.txt src/tools/CMakeLists.txt \
      --replace-fail 'set(CMAKE_CXX_STANDARD 17)' 'set(CMAKE_CXX_STANDARD 20)' \
      --replace-fail '-std=c++17' '-std=c++20'

    # SWIG >= 4.3 no longer aliases PyString_*/PyInt_*, so replace with the Python 3 C API equivalents
    substituteInPlace binding/include/casa_typemaps.i \
      --replace-fail 'PyString_Check' 'PyBytes_Check' \
      --replace-fail 'PyString_AsString' 'PyBytes_AsString' \
      --replace-fail 'PyInt_Check' 'PyLong_Check' \
      --replace-fail 'PyInt_AsLong' 'PyLong_AsLong'

    # On darwin, setup.py bundles gfortran's libgcc into the wheel, which fails with the Nix gfortran
    # wrapper; the libraries already link the gfortran runtime from the store
    substituteInPlace setup.py \
      --replace-fail 'copy_tree(gcc_dir, casac_lib_dir)' 'pass'
  '';

  # Tests require a full CASA data directory and network access
  doCheck = false;

  passthru.updateScript = writeShellScript "update-casatools" ''
    set -euo pipefail
    version=$(${lib.getExe curl} -s https://pypi.org/pypi/casatools/json | ${lib.getExe gnugrep} -oP '"version"\s*:\s*"\K[^"]+' | head -1)
    ${lib.getExe' common-updater-scripts "update-source-version"} python3Packages.casatools "$version"

    # Extract the jar filename from the xml-casa script at the new tag
    jar_name=$(${lib.getExe curl} -s \
      "https://open-bitbucket.nrao.edu/rest/api/1.0/projects/CASA/repos/casa6/raw/casatools/scripts/xml-casa?at=refs/tags/$version" | \
      ${lib.getExe gnugrep} -oP '(?<=jarfile_name = ").*(?=")')
    jar_url="http://casa.nrao.edu/download/devel/xml-casa/java/$jar_name"
    jar_sri=$(nix-prefetch-url --type sha256 "$jar_url" | xargs nix hash convert --hash-algo sha256 --to sri)

    nix_file=pkgs/development/python-modules/casatools/default.nix
    ${lib.getExe gnused} -i \
      -e "s|xml-casa-assembly-[^ \"]*\.jar|$jar_name|" \
      -e "s|hash = \"sha256-.*\"; # xml-jar|hash = \"$jar_sri\"; # xml-jar|" \
      "$nix_file"
  '';

  meta = {
    description = "Python interface to core radio astronomy data processing routines";
    homepage = "https://casa.nrao.edu/";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ activexray ];
  };
})
