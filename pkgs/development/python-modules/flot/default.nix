{
  lib,
  buildPythonPackage,
  fetchPypi,
  pythonOlder,
  tomli,
  pytestCheckHook,
  responses,
  testpath,
}:

buildPythonPackage (finalAttrs: {
  pname = "flot";
  version = "0.7.3";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-9tHp8qEfopDsyvfxUYBQUDWG9m6W4gIwYogcQQijxsw=";
  };

  preBuild = ''
    export PYTHONPATH="$PWD''${PYTHONPATH:+:$PYTHONPATH}"
  '';

  pypaBuildFlags = [ "--skip-dependency-check" ];

  dependencies = lib.optionals (pythonOlder "3.11") [
    tomli
  ];

  nativeCheckInputs = [
    pytestCheckHook
    responses
    testpath
    tomli
  ];

  disabledTests = [
    # Expects source directory to be named "flot"
    "test_editable"
  ];

  pythonImportsCheck = [ "flot" ];

  meta = {
    description = "Simple tool to easily build multiple packages from a single repo";
    homepage = "https://github.com/aboutcode-org/flot";
    license = with lib.licenses; [
      bsd3
      bsd2
    ];
    maintainers = [ ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "flot";
  };
})
