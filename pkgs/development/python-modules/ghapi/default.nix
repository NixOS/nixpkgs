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
  version = "2.1.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AnswerDotAI";
    repo = "ghapi";
    tag = finalAttrs.version;
    hash = "sha256-yjn7hxiunK2/IcCeCRgk4Z4Fvsh2pwWu/ozBqmBe+jI=";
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
