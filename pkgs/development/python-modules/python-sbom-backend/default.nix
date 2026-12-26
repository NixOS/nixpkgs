{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  flit-core,
  pytest-mock,
  pytestCheckHook,
  python-sbom,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-sbom-backend";
  version = "0.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tox-dev";
    repo = "python-sbom";
    tag = "python-sbom-backend/${finalAttrs.version}";
    hash = "sha256-ZwOqMDjKfJu6zWKKFa9ekp+lMjOXFjzvsU0ZMUksq0g=";
  };

  sourceRoot = "${finalAttrs.src.name}/python-sbom-backend";

  build-system = [ flit-core ];

  nativeCheckInputs = [
    pytest-mock
    pytestCheckHook
  ];

  pytestFlags = [
    "-p"
    "no:cacheprovider"
  ];

  pythonImportsCheck = [ "python_sbom_backend" ];

  meta = {
    description = "Build backend for python-sbom";
    homepage = "https://github.com/tox-dev/python-sbom";
    license = lib.licenses.mit;
    inherit (python-sbom.meta) maintainers;
  };
})
