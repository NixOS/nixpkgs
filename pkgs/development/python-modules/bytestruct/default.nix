{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  pytestCheckHook,
  setuptools,
  setuptools-scm,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "bytestruct";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.2.0";
=======
<<<<<<< HEAD
  version = "0.2.0";
=======
  version = "0.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.3.0";
=======
  version = "0.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "doronz88";
    repo = "bytestruct";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Uc1RlBgVQ0PZYDHhm1QsWME/7qdFeixKUoDQUpV0H1k=";
=======
<<<<<<< HEAD
    hash = "sha256-Uc1RlBgVQ0PZYDHhm1QsWME/7qdFeixKUoDQUpV0H1k=";
=======
    hash = "sha256-RckLsNfYvRDns4hf99T/LHAk5EpCS2WzGkc04As1A0g=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-RckLsNfYvRDns4hf99T/LHAk5EpCS2WzGkc04As1A0g=";
=======
    hash = "sha256-Uc1RlBgVQ0PZYDHhm1QsWME/7qdFeixKUoDQUpV0H1k=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    typing-extensions
  ];

  pythonImportsCheck = [ "bytestruct" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/doronz88/bytestruct/releases/tag/${finalAttrs.src.tag}";
    description = "Typed, dependency-free binary records and codecs on top of struct";
    homepage = "https://github.com/doronz88/bytestruct";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
