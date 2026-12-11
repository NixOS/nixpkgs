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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "10.9.0";
=======
<<<<<<< HEAD
  version = "10.9.0";
=======
  version = "11.0.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "11.0.0";
=======
  version = "10.9.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "workos";
    repo = "workos-python";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-NF7D93EhquwdnPd2mQpgRhXnaT5lLoTJx+CGMMKAkXc=";
=======
<<<<<<< HEAD
    hash = "sha256-NF7D93EhquwdnPd2mQpgRhXnaT5lLoTJx+CGMMKAkXc=";
=======
    hash = "sha256-rJb/faj38HNA1tzqZ0MJsl04Ke/L1P+zjLAduCx1njc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-rJb/faj38HNA1tzqZ0MJsl04Ke/L1P+zjLAduCx1njc=";
=======
    hash = "sha256-NF7D93EhquwdnPd2mQpgRhXnaT5lLoTJx+CGMMKAkXc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ uv-build ];

  dependencies = [
    cryptography
    httpx2
    pyjwt
    typing-extensions
  ];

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
