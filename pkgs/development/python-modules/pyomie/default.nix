{
  lib,
  aiohttp,
  aiointercept,
  buildPythonPackage,
  click,
  deepdiff,
  fetchFromGitHub,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  rich,
  typer,
  tzdata,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyomie";
  version = "1.2.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "luuuis";
    repo = "pyomie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ca3ha7MpqheJt6Ei1mI7D0oIc8t+4G5ixdNkuK6LfFM=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'uv_build>=0.13.13,<0.14' uv_build
  '';

  build-system = [ uv-build ];

  dependencies = [
    aiohttp
    tzdata
  ];

  optional-dependencies = {
    cli = [
      click
      rich
      typer
    ];
  };

  nativeCheckInputs = [
    aiointercept
    deepdiff
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "pyomie" ];

  meta = {
    description = "Client for OMIE - Spain and Portugal electricity market data";
    homepage = "https://github.com/luuuis/pyomie";
    changelog = "https://github.com/luuuis/pyomie/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
