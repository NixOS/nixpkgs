{
  lib,
  buildPythonPackage,
  fenics-basix,
  scikit-build-core,
  nanobind,
  cmake,
  ninja,
  pkg-config,
  numpy,
  sympy,
  scipy,
  matplotlib,
  fenics-ufl,
  pytest-xdist,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fenics-basix";
  inherit (fenics-basix) version src;
  pyproject = true;

  preConfigure = ''
    cd python
  '';

  dontUseCmakeConfigure = true;

  build-system = [
    scikit-build-core
    nanobind
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    fenics-basix
  ];

  dependencies = [
    numpy
  ];

  # The extension links libbasix; keep the C++ library available to dependents.
  propagatedBuildInputs = [
    fenics-basix
  ];

  pythonImportsCheck = [
    "basix"
  ];

  nativeCheckInputs = [
    sympy
    scipy
    matplotlib
    fenics-ufl
    pytest-xdist
    pytestCheckHook
  ];

  preCheck = ''
    cd ../test
  '';

  meta = {
    homepage = "https://fenicsproject.org";
    downloadPage = "https://github.com/fenics/basix";
    description = "Basix Python interface";
    changelog = "https://github.com/fenics/basix/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ qbisi ];
  };
})
