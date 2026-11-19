{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  pytest-benchmark,
  pytest-regressions,
  codefind,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "ovld";
  version = "0.5.18";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "breuleux";
    repo = "ovld";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Y84Azx19NNnBSoW4A+B9hsvN0Rs6+5vMebPi1Pdf8e4=";
  };

  build-system = [ hatchling ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-benchmark
    pytest-regressions
    codefind
  ];

  pythonImportsCheck = [ "ovld" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Overloading Python functions";
    homepage = "https://ovld.readthedocs.io/en/latest/";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.fluffy-den ];
  };
})
