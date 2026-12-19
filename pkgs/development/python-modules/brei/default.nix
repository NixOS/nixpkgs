{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  click,
  msgspec,
  rich,
  rich-click,
  pytestCheckHook,
  hypothesis,
  pytest-asyncio,
  pytest-timeout,
}:

buildPythonPackage (finalAttrs: {
  pname = "brei";
  version = "0.3.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "entangled";
    repo = "brei";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VyIv0MP9RtikBDg50mZKcz7qfRotYIV9jsCV5WsQtrM=";
  };

  build-system = [ hatchling ];

  dependencies = [
    click
    msgspec
    rich
    rich-click
  ];

  nativeCheckInputs = [
    pytestCheckHook
    hypothesis
    pytest-asyncio
    pytest-timeout
  ];

  pythonImportsCheck = [
    "brei"
  ];

  meta = {
    description = "Minimal build system";
    homepage = "https://github.com/entangled/brei";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ mjm ];
  };
})
