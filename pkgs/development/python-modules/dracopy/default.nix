{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  scikit-build,
  wheel,

  # nativeBuildInputs
  cmake,
  gnumake,
  cython,
  numpy,
  autoPatchelfHook,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "dracopy";
  version = "2.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "seung-lab";
    repo = "DracoPy";
    tag = "${finalAttrs.version}";
    hash = "sha256-nrGEHbBJ7BQFzJPq/KfMCe/LsYN7KViqEbfubo5W6GE=";
    fetchSubmodules = true;
  };

  build-system = [
    setuptools
    scikit-build
    wheel
  ];

  nativeBuildInputs = [
    cmake
    gnumake
    cython
    numpy
    autoPatchelfHook
  ];

  dependencies = [ numpy ];

  # The mesh-building code passes a str literal where a Cython char* is
  # expected, which fails to compile with Cython 3.
  postPatch = ''
    sed -i 's/push_back("")/push_back(b"")/g' src/DracoPy.pyx
  '';

  # setup.py drives scikit-build against ./draco itself; there is no top-level
  # CMakeLists.txt for the CMake hook to configure.
  dontUseCmakeConfigure = true;

  nativeCheckInputs = [
    pytestCheckHook
    numpy
  ];

  pythonImportsCheck = [ "DracoPy" ];

  meta = {
    description = "Python wrapper for the Draco mesh compression library";
    homepage = "https://github.com/seung-lab/DracoPy";
    license = lib.licenses.asl20;
    mainProgram = "draco_encoder";
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
