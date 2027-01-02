{
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  freezegun,
  hatch-regex-commit,
  hatchling,
  httpx2,
  lib,
  ms-cv,
  platformdirs,
  pydantic,
  pytest-asyncio,
  pytestCheckHook,
  respx2,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-xbox";
  version = "0.4.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tr4nt0r";
    repo = "python-xbox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WC0ESxdi5HiEhiCgU2m9fWcNIVewBw7cZ/lJkAKdk4E=";
  };

  build-system = [
    hatch-regex-commit
    hatchling
  ];

  dependencies = [
    cryptography
    httpx2
    ms-cv
    pydantic
  ];

  optional-dependencies = {
    cli = [
      platformdirs
    ];
  };

  pythonImportsCheck = [ "pythonxbox" ];

  nativeCheckInputs = [
    freezegun
    pytest-asyncio
    pytestCheckHook
    respx2
  ];

  meta = {
    changelog = "https://github.com/tr4nt0r/python-xbox/releases/tag/${finalAttrs.src.tag}";
    description = "Library to authenticate with Xbox Network and use their API";
    homepage = "https://github.com/tr4nt0r/python-xbox";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
