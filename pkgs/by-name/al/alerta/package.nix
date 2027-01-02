{
  lib,
  python3,
  fetchFromGitHub,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "alerta";
  version = "8.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "alerta";
    repo = "python-alerta-client";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QVe09K6DetGQQAThe/K6gmFKEFX1/FUTThrLjvdq72o=";
  };

  build-system = with python3.pkgs; [ setuptools ];

  dependencies = with python3.pkgs; [
    click
    requests
    requests-hawk
    pytz
    tabulate
  ];

  pythonImportsCheck = [ "alertaclient" ];

  nativeCheckInputs = with python3.pkgs; [
    pytestCheckHook
    requests-mock
  ];

  # AlertTestCases attempt to connect to alerta api
  disabledTests = [ "AlertTestCase" ];

  meta = {
    homepage = "https://alerta.io";
    description = "Monitoring System command-line interface";
    mainProgram = "alerta";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ eljamm ];
  };
})
