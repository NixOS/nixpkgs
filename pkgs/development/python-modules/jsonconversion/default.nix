{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  pdm-backend,

  # dependencies
  numpy,

  # tests
  pytestCheckHook,
  pythonAtLeast,
}:

buildPythonPackage (finalAttrs: {
  pname = "jsonconversion";
  version = "2.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "DLR-RM";
    repo = "python-jsonconversion";
    tag = finalAttrs.version;
    hash = "sha256-LEWMJBMK5TWk9vyvRpUiY9erGBtLJbdGGEsvXQdfF/E=";
  };

  # Python 3.15 removed the private _make_iterencode isinstance argument
  # in https://github.com/python/cpython/pull/141687.
  patches = lib.optionals (pythonAtLeast "3.15") [
    ./python-3.15.patch
  ];

  build-system = [
    pdm-backend
  ];

  dependencies = [
    numpy
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [ "jsonconversion" ];

  # Since Python 3.13, JSONEncoder converts integer indents to strings before
  # calling _make_iterencode. JSONExtendedEncoder does not, causing a TypeError.
  disabledTestPaths = lib.optionals (pythonAtLeast "3.13") [
    "test/test_formatting.py::test_dict"
  ];

  meta = {
    description = "This python module helps converting arbitrary Python objects into JSON strings and back";
    homepage = "https://github.com/DLR-RM/python-jsonconversion";
    changelog = "https://github.com/DLR-RM/python-jsonconversion/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ terlar ];
  };
})
