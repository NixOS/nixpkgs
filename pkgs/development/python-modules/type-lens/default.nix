{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  eval-type-backport,
  typing-extensions,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "type-lens";
  version = "0.2.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "litestar-org";
    repo = "type-lens";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hM+j/Bgbz0ZfkRdNZTBu3fD+QtGUIqJwS8uZNbLLhNg=";
  };

  build-system = [ hatchling ];

  dependencies = [
    eval-type-backport
    typing-extensions
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "type_lens" ];

  meta = {
    description = "Runtime type introspection utilities";
    homepage = "https://https://github.com/litestar-org/type-lens";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sigmanificient ];
  };
})
