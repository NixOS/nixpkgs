{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  httpx,
  setuptools,
  pytest-asyncio,
  pytestCheckHook,
  requests,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "resend";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.56.2";
=======
<<<<<<< HEAD
  version = "2.56.2";
=======
  version = "2.57.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.57.1";
=======
  version = "2.56.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "resend";
    repo = "resend-python";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-7SHg/cFV12T0mrqRo2TaaFFhz+lH9cW9wJQg8nCzIHc=";
=======
<<<<<<< HEAD
    hash = "sha256-7SHg/cFV12T0mrqRo2TaaFFhz+lH9cW9wJQg8nCzIHc=";
=======
    hash = "sha256-hg0sIaxCc8R0d7iFMhsAErVPYTseRuRSk+D7U3PBwaw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-hg0sIaxCc8R0d7iFMhsAErVPYTseRuRSk+D7U3PBwaw=";
=======
    hash = "sha256-7SHg/cFV12T0mrqRo2TaaFFhz+lH9cW9wJQg8nCzIHc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [
    requests
    typing-extensions
  ];

  optional-dependencies = {
    async = [ httpx ];
  };

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  pythonImportsCheck = [ "resend" ];

  meta = {
    description = "SDK for Resend";
    homepage = "https://github.com/resend/resend-python";
    changelog = "https://github.com/resend/resend-python/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
