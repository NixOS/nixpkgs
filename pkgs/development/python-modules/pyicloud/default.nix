{
  lib,
  buildPythonPackage,
  certifi,
  click,
  cryptography,
  fetchFromGitHub,
  fido2,
  keyring,
  keyrings-alt,
  mcp,
  protobuf,
  pydantic,
  pytest-asyncio,
  pytest-socket,
  pytestCheckHook,
  pythonAtLeast,
  requests,
  rich,
  setuptools,
  setuptools-scm,
  srp,
  tinyhtml,
  typer,
  typing-extensions,
  tzlocal,
  urllib3,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyicloud";
  version = "2026.11.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "timlaing";
    repo = "pyicloud";
    tag = finalAttrs.version;
    hash = "sha256-zAyitxluJcpumGPNhpnFoMpkJet+yfq+609WboKMKF4=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail ', "--timeout=2"' ""
  '';

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    certifi
    cryptography
    fido2
    keyring
    keyrings-alt
    protobuf
    pydantic
    requests
    srp
    tinyhtml
    typing-extensions
    tzlocal
  ];

  pythonRelaxDeps = [
    "pydantic"
    "tzlocal"
  ];

  optional-dependencies = {
    all = lib.concatAttrValues (lib.removeAttrs finalAttrs.passthru.optional-dependencies [ "all" ]);
    cli = [
      click
      rich
      typer
    ];
    mcp = [
      mcp
      urllib3
    ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytest-socket
    pytestCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.all;

  disabledTestPaths = [
    # requires directory owned by root
    #     pyicloud.services.mail.exceptions.UnsafeSyncStorage: Mail state requires trusted parent directories
    "tests/test_mail_sync_cli.py"
    "tests/test_mail_sync_storage.py"
  ];

  pythonImportsCheck = [ "pyicloud" ];

  meta = {
    description = "Module to interact with iCloud webservices";
    mainProgram = "icloud";
    homepage = "https://github.com/timlaing/pyicloud";
    changelog = "https://github.com/timlaing/pyicloud/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.mic92 ];
  };
})
