{
  lib,
  buildPythonPackage,
  stdenv,
  fetchFromGitHub,

  # build-system
  hatchling,

  # dependencies
  decorator,
  h11,
  puremagic,
  typing-extensions,
  urllib3,

  # optional-dependencies
  xxhash,
  pook,

  # tests
  aiohttp,
  asgiref,
  cacert,
  fastapi,
  gevent,
  httpx,
  psutil,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  redis,
  redisTestHook,
  requests,
  sure,

}:

buildPythonPackage (finalAttrs: {
  pname = "mocket";
  version = "3.15.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mindflayer";
    repo = "python-mocket";
    tag = finalAttrs.version;
    hash = "sha256-gMvBOQEVCgDdxH4lMpofklBCfQJz6UqHev72olbNoKg=";
  };

  build-system = [ hatchling ];

  dependencies = [
    decorator
    h11
    puremagic
    typing-extensions
    urllib3
  ];

  optional-dependencies = {
    pook = [ pook ];
    speedups = [ xxhash ];
  };

  nativeCheckInputs = [
    aiohttp
    asgiref
    cacert
    fastapi
    gevent
    httpx
    psutil
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    redis
    redisTestHook
    requests
    sure
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # Skip http tests, they require network access
  env.SKIP_TRUE_HTTP = true;

  __darwinAllowLocalNetworking = true;

  disabledTestPaths = [
    # redis.exceptions.ConnectionError: Error while reading from socket: (0,)
    "tests/test_redis.py"
  ];

  disabledTests = [
    # tests that require network access (like DNS lookups)
    "test_aiohttp"
    "test_asyncio_record_replay"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # fails on darwin due to upstream bug: https://github.com/mindflayer/python-mocket/issues/287
    "test_httprettish_httpx_session"
  ];

  pythonImportsCheck = [ "mocket" ];

  meta = {
    changelog = "https://github.com/mindflayer/python-mocket/releases/tag/${finalAttrs.src.tag}";
    description = "Socket mock framework for all kinds of sockets including web-clients";
    homepage = "https://github.com/mindflayer/python-mocket";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
})
