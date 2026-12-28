{
  lib,
  buildPythonPackage,
  certifi,
  cryptography,
  fetchFromGitHub,
  idna,
  nix-update-script,
  pytestCheckHook,
  requests,
  setuptools,
  urllib3,
}:

buildPythonPackage (finalAttrs: {
  pname = "keeper-secrets-manager-core";
  version = "18.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Keeper-Security";
    repo = "secrets-manager";
    tag = "python-sdk-v${finalAttrs.version}";
    hash = "sha256-Yz0wv3X0F65vDRvIuQbLn1gVJnZI30t+ctPqxCNoIzA=";
  };

  sourceRoot = "${finalAttrs.src.name}/sdk/python/core";

  build-system = [ setuptools ];

  # requires urllib3 >= 2.8.0; nixpkgs provides 2.7.0
  pythonRelaxDeps = [ "urllib3" ];

  dependencies = [
    certifi
    cryptography
    idna
    requests
    urllib3
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "keeper_secrets_manager_core" ];

  # the monorepo also tags the other SDKs
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=python-sdk-v(.*)" ];
  };

  meta = {
    description = "Python SDK for Keeper Secrets Manager";
    homepage = "https://github.com/Keeper-Security/secrets-manager";
    changelog = "https://github.com/Keeper-Security/secrets-manager/releases/tag/python-sdk-v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ delafthi ];
  };
})
