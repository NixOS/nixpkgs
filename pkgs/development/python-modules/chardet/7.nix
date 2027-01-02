{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "chardet";
  version = "7.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "chardet";
    repo = "chardet";
    tag = finalAttrs.version;
    hash = "sha256-AwyQ5+vNMINdkJBHHq8dBa4br3TA4hpYMK9E82zrC6U=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  preCheck = ''
    ln -s ${
      fetchFromGitHub {
        name = "chardet-test-data-${finalAttrs.version}";
        owner = "chardet";
        repo = "test-data";
        tag = finalAttrs.version;
        hash = "sha256-JZjRfUb+8a1crXbCxmcT2ZzWvNt+Ln6fM0c18kUrDsY=";
      }
    } tests/data
  '';

  pythonImportsCheck = [ "chardet" ];

  meta = {
    changelog = "https://github.com/chardet/chardet/releases/tag/${finalAttrs.src.tag}";
    description = "Universal encoding detector";
    mainProgram = "chardetect";
    homepage = "https://github.com/chardet/chardet";
    license = lib.licenses.bsd0;
    maintainers = [ ];
  };
})
