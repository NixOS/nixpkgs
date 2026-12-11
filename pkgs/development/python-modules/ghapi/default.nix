{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fastcore,
  fastspec,
  packaging,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "ghapi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.1.6";
=======
<<<<<<< HEAD
  version = "2.1.6";
=======
  version = "2.1.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.1.7";
=======
  version = "2.1.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AnswerDotAI";
    repo = "ghapi";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-yjn7hxiunK2/IcCeCRgk4Z4Fvsh2pwWu/ozBqmBe+jI=";
=======
<<<<<<< HEAD
    hash = "sha256-yjn7hxiunK2/IcCeCRgk4Z4Fvsh2pwWu/ozBqmBe+jI=";
=======
    hash = "sha256-MIxogtl8NxV0ix3esWUn4LMExsRZACZBio6iwrNsL9M=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-MIxogtl8NxV0ix3esWUn4LMExsRZACZBio6iwrNsL9M=";
=======
    hash = "sha256-yjn7hxiunK2/IcCeCRgk4Z4Fvsh2pwWu/ozBqmBe+jI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [
    fastcore
    fastspec
    packaging
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "ghapi" ];

  meta = {
    description = "Python interface to GitHub's API";
    homepage = "https://github.com/AnswerDotAI/ghapi";
    changelog = "https://github.com/AnswerDotAI/ghapi/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
