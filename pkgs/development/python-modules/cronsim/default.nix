{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "cronsim";
  version = "2.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cuu508";
    repo = "cronsim";
    tag = finalAttrs.version;
    hash = "sha256-fM5abY5OBJ5DD3COoF+gVuLw4AS0bWhOuvKAp8ZHgUg=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "cronsim" ];

  meta = {
    description = "Cron expression parser and evaluator";
    homepage = "https://github.com/cuu508/cronsim";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ phaer ];
  };
})
