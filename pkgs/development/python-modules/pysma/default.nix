{
  lib,
  aiohttp,
  aioresponses,
  attrs,
  buildPythonPackage,
  fetchFromGitHub,
  jmespath,
  modbus-connection,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "pysma";
  version = "1.1.16";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kellerza";
    repo = "pysma";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EjSRJWzB+WkYRlSOu/1yDKeRsI4G7LsGPCUdcKb1Mq4=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "uv-build>=0.9,<0.11" uv-build
  '';

  build-system = [ uv-build ];

  dependencies = [
    aiohttp
    jmespath
    modbus-connection
  ]
  ++ modbus-connection.optional-dependencies.tmodbus;

  nativeCheckInputs = [
    aioresponses
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "pysma" ];

  meta = {
    description = "Python library for interacting with SMA Solar's WebConnect";
    homepage = "https://github.com/kellerza/pysma";
    changelog = "https://github.com/kellerza/pysma/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
