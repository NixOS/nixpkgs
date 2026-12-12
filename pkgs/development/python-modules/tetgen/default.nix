{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  scikit-build-core,
  nanobind,

  # nativeBuildInputs
  cmake,
  ninja,
  autoPatchelfHook,

  # buildInputs
  python,
  numpy,

  # tests
  pytestCheckHook,
  meshio,
  pyvista,
}:

buildPythonPackage (finalAttrs: {
  pname = "tetgen";
  version = "0.8.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pyvista";
    repo = "tetgen";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oBr1OtA6dlT5UFmyQjBVt8XwXDz23x/o/O5FlkD7HMI=";
  };

  build-system = [
    scikit-build-core
    nanobind
  ];

  nativeBuildInputs = [
    cmake
    ninja
    autoPatchelfHook
  ];

  buildInputs = [
    python
    numpy
  ];

  # CMakeLists.txt imports nanobind with find_package(nanobind CONFIG), which
  # does not look at site-packages on its own. The nanobind Python package
  # ships its CMake config under site-packages/nanobind/cmake.
  preConfigure = ''
    export nanobind_DIR="${nanobind}/lib/${python.libPrefix}/site-packages/nanobind/cmake"
  '';

  # scikit-build-core drives CMake itself.
  dontUseCmakeConfigure = true;

  nativeCheckInputs = [
    pytestCheckHook
    meshio
    pyvista
  ];

  # test_mesh_repair requires pymeshfix, which is not packaged in nixpkgs.
  disabledTests = [ "test_mesh_repair" ];

  pythonImportsCheck = [ "tetgen" ];

  meta = {
    description = "Python interface to the TetGen tetrahedral mesh generator";
    homepage = "https://github.com/pyvista/tetgen";
    # The bindings are MIT, the bundled TetGen C++ sources are AGPL-3.0-or-later.
    license = [
      lib.licenses.mit
      lib.licenses.agpl3Plus
    ];
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
