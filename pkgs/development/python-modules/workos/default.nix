{
  lib,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  httpx2,
  nix-update-script,
  pyjwt,
  pytest-asyncio,
  pytestCheckHook,
  typing-extensions,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "workos";
  version = "11.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "workos";
    repo = "workos-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Nxgg4BGx678gyqU9k5UNQV4L7UMKX2SFWpLS/Cn9UUk=";
  };

  pythonRelaxDeps = [ "cryptography" ];

  build-system = [ uv-build ];

  dependencies = [
    cryptography
    httpx2
    pyjwt
    typing-extensions
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  pythonImportsCheck = [ "workos" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Python SDK for interacting with the WorkOS API";
    homepage = "https://github.com/workos/workos-python";
    changelog = "https://github.com/workos/workos-python/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
