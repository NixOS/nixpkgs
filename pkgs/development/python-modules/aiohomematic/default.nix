{
  lib,
  aiohttp,
  bash,
  buildPythonPackage,
  fetchFromGitHub,
  freezegun,
  godevccu,
  openccu-data,
  openssl,
  orjson,
  pydantic,
  pytest-asyncio,
  pytest-socket,
  pytest-xdist,
  pytestCheckHook,
  python-slugify,
  pythonOlder,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiohomematic";
  version = "2026.12.17";
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "SukramJ";
    repo = "aiohomematic";
    tag = finalAttrs.version;
    hash = "sha256-qENJXVs3YV48+Sei+XPFr0qzTi0nYIx1Iq0Xa78ZhEE=";
  };

  postPatch = ''
    test "$(cat .godevccu-version)" = "v${godevccu.version}" \
      || (echo "error: godevccu version does not match .godevccu-version" && exit 1)

    patchShebangs script/install_godevccu.sh
    substituteInPlace tests/test_install_godevccu.py \
      --replace-fail '/usr/bin/env bash' '${lib.getExe bash}'
  '';

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    openccu-data
    orjson
    pydantic
    python-slugify
  ];

  nativeCheckInputs = [
    freezegun
    godevccu
    openssl
    pytest-asyncio
    pytest-xdist
    pytest-socket
    pytestCheckHook
  ];

  __darwinAllowLocalNetworking = true;

  disabledTestPaths = [
    "tests/benchmarks"
  ];

  pythonImportsCheck = [ "aiohomematic" ];

  meta = {
    description = "Module to interact with HomeMatic devices";
    homepage = "https://github.com/SukramJ/aiohomematic";
    changelog = "https://github.com/SukramJ/aiohomematic/blob/${finalAttrs.src.tag}/changelog.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dotlambda
      fab
    ];
  };
})
