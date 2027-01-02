{
  lib,
  aiofiles,
  aiosqlite,
  buildPythonPackage,
  cbor2,
  dbutils,
  fetchFromGitHub,
  msgpack,
  pymysql,
  pytest-asyncio,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "persist-queue";
  version = "1.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "peter-wangxu";
    repo = "persist-queue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Et8sn0AFD2zbBAqtEWOgh3Winoe3R7rdVmYUmnUpU64=";
  };

  build-system = [ setuptools ];

  optional-dependencies = {
    async = [
      aiofiles
      aiosqlite
    ];
    extra = [
      cbor2
      dbutils
      msgpack
      pymysql
    ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  pythonImportsCheck = [ "persistqueue" ];

  meta = {
    description = "Thread-safe disk based persistent queue in Python";
    homepage = "https://github.com/peter-wangxu/persist-queue";
    changelog = "https://github.com/peter-wangxu/persist-queue/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ huantian ];
  };
})
