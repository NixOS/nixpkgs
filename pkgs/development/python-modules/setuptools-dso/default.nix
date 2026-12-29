{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # tests
  nose2,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "setuptools-dso";
  version = "2.12.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "epics-base";
    repo = "setuptools_dso";
    tag = finalAttrs.version;
    hash = "sha256-oCu+TDLss2Q8mbyun7O5IElnwFUCJPCgNwl2mcYYieU=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [
    nose2
    pytestCheckHook
  ];

  meta = {
    description = "Setuptools extension for building non-Python Dynamic Shared Objects";
    homepage = "https://github.com/mdavidsaver/setuptools_dso";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ marius851000 ];
  };
})
