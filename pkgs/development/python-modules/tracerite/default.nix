{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hatch-vcs,
  html5tagger,
  pytestCheckHook,
  beautifulsoup4,
  numpy,
}:

buildPythonPackage rec {
  pname = "tracerite";
  version = "2.6.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sanic-org";
    repo = "tracerite";
    tag = "v${version}";
    hash = "sha256-4vLy6A2ZH4R1g11K56Ts8BbFU4yiqxqABrgN0xHz8vk=";
  };

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    html5tagger
  ];

  nativeCheckInputs = [
    pytestCheckHook
    beautifulsoup4
    numpy
  ];

  pythonImportsCheck = [ "tracerite" ];

  disabledTestPaths = [
    # requiring torch to test tensor rendering in tracebacks is too expensive
    "tests/test_inspector_torch.py"
  ];

  meta = {
    description = "Tracebacks for Humans in Jupyter notebooks";
    homepage = "https://github.com/sanic-org/tracerite";
    changelog = "https://github.com/sanic-org/tracerite/releases/tag/${src.tag}";
    # See https://github.com/sanic-org/tracerite/issues/13
    license = with lib.licenses; [
      mit
      publicDomain
      unlicense
    ];
    maintainers = with lib.maintainers; [ p0lyw0lf ];
  };
}
