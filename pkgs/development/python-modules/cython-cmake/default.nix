{
  buildPythonPackage,
  cython,
  fetchFromGitHub,
  hatchling,
  hatch-vcs,
  lib,
}:

buildPythonPackage (finalAttrs: {
  pname = "cython-cmake";
  version = "0.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scikit-build";
    repo = "cython-cmake";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Gt2sI+kmV284SFLj4N5EV7glp2IxFX5ttXTB9iU4xU0=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    cython
  ];

  meta = {
    changelog = "https://github.com/scikit-build/cython-cmake/releases/tag/${finalAttrs.src.tag}";
    description = "CMake helpers for building Cython modules";
    homepage = "https://github.com/scikit-build/cython-cmake";
    license = lib.licenses.asl20;
    mainProgram = "cython-cmake";
    maintainers = with lib.maintainers; [ hythera ];
  };
})
