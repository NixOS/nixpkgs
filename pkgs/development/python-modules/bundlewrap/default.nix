{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  bcrypt,
  cryptography,
  jinja2,
  librouteros,
  mako,
  packaging,
  pyyaml,
  requests,
  setuptools,
  tomlkit,
  pytestCheckHook,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "bundlewrap";
  version = "5.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "bundlewrap";
    repo = "bundlewrap";
    tag = finalAttrs.version;
    hash = "sha256-y+Q0ZnqUqcUw4owV0naun+w88oT8bMQC5zS1C0LkRsA=";
  };

  build-system = [ setuptools ];

  dependencies = [
    bcrypt
    cryptography
    jinja2
    mako
    packaging
    pyyaml
    requests
    tomlkit
    librouteros
  ];

  pythonImportsCheck = [ "bundlewrap" ];

  nativeCheckInputs = [
    pytestCheckHook
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/bw";

  enabledTestPaths = [
    # only unit tests as integration tests need a OpenSSH client/server setup
    "tests/unit"
  ];

  meta = {
    homepage = "https://bundlewrap.org/";
    description = "Easy, Concise and Decentralized Config management with Python";
    changelog = "https://github.com/bundlewrap/bundlewrap/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    mainProgram = "bw";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ wamserma ];
  };
})
