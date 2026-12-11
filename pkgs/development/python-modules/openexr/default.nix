{
  lib,
  buildPythonPackage,
  pytestCheckHook,
  pkgs,
  cmake,
  ninja,
  numpy,
  pybind11,
  scikit-build-core,
  imath,
}:

buildPythonPackage {
  pname = "openexr";
  inherit (pkgs.openexr) version src;
  pyproject = true;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "==" ">=" \
      --replace-fail "cmake.targets" "build.targets"
<<<<<<< HEAD
=======
=======
  # pythonRelaxDeps does not work here, because the problematic dependencies are in build-system
  postPatch = ''
    sed -i 's/==[^"]*"/"/g' pyproject.toml
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # pythonRelaxDeps does not work here, because the problematic dependencies are in build-system
  postPatch = ''
    sed -i 's/==[^"]*"/"/g' pyproject.toml
=======
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "==" ">=" \
      --replace-fail "cmake.targets" "build.targets"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  cmakeFlags = [
    "-DOPENEXR_FORCE_INTERNAL_IMATH=OFF"
  ];

  build-system = [
    cmake
    ninja
    pybind11
    scikit-build-core
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    imath
  ];

  dependencies = [
    numpy
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  enabledTestPaths = [
    "src/wrappers/python/tests"
  ];

  pythonImportsCheck = [
    "OpenEXR"
  ];

  meta = {
    description = "Python bindings for the OpenEXR image file format";
    inherit (pkgs.openexr.meta) homepage changelog license;
    maintainers = with lib.maintainers; [ ambossmann ];
  };
}
