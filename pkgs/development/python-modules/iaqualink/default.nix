{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatch-vcs,
  hatchling,
  httpx-retries,
  httpx-ws,
  httpx,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  pyyaml,
  respx,
  syrupy,
  typer,
}:

buildPythonPackage (finalAttrs: {
  pname = "iaqualink";
  version = "0.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "flz";
    repo = "iaqualink-py";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zpKZd6t5z7xLAZkXdedIWiRKzg2P5KLnXUXTtTXjkbc=";
  };

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    httpx
    httpx-retries
    httpx-ws
  ]
  ++ httpx.optional-dependencies.http2;

  optional-dependencies = {
    cli = [
      pyyaml
      typer
    ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    respx
    syrupy
    typer
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  pythonImportsCheck = [ "iaqualink" ];

  meta = {
    description = "Python library for Jandy iAqualink";
    homepage = "https://github.com/flz/iaqualink-py";
    changelog = "https://github.com/flz/iaqualink-py/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ fab ];
  };
})
