{
  lib,
  python3Packages,
  fetchFromGitHub,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "keeper-commander";
  version = "18.1.12";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Keeper-Security";
    repo = "Commander";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fZhPQirk8OvbIoeg9GNGs4dzm0esNEVkL8G/Q2bpFQY=";
  };

  build-system = with python3Packages; [
    setuptools
    setuptools-scm
  ];

  # requires protobuf<7,>=6.33.5; nixpkgs provides 7.36.2
  pythonRelaxDeps = [ "protobuf" ];

  dependencies =
    with python3Packages;
    [
      asciitree
      bcrypt
      zxcvbn
      colorama
      cryptography
      fido2
      flask
      flask-limiter
      keeper-secrets-manager-core
      prompt-toolkit
      protobuf
      googleapis-common-protos
      psutil
      pycryptodomex
      pyngrok
      pyperclip
      python-dotenv
      keyring
      platformdirs
      requests
      tabulate
      websockets
      keeper-pam-webrtc-rs
      pydantic
      fpdf2
      tzlocal
      keeper-mlkem
      textual
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      cbor2
      pyobjc-framework-LocalAuthentication
    ];

  # Required for tests to pass on darwin
  __darwinAllowLocalNetworking = true;
  nativeCheckInputs = [
    python3Packages.pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  # tests/ holds integration tests that need a live Keeper account
  enabledTestPaths = [ "unit-tests" ];
  versionCheckKeepEnvironment = [ "HOME" ];

  meta = {
    description = "Python-based CLI and SDK interface to the Keeper Security platform";
    homepage = "https://www.keepersecurity.com/features/cli-vault-access/";
    changelog = "https://github.com/Keeper-Security/Commander/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      delafthi
    ];
    mainProgram = "keeper";
  };
})
