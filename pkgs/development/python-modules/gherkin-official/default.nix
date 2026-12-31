{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  pytestCheckHook,
  typing-extensions,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "gherkin-official";
  version = "43.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cucumber";
    repo = "gherkin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VyPC4a0GuIX6UTpeXoNscz0qPqQUBX3aJ8fMiKm5WHw=";
  };

  sourceRoot = "${finalAttrs.src.name}/python";

  pythonRelaxBuildSystem = [ "uv_build" ];

  build-system = [ uv-build ];

  dependencies = [
    typing-extensions
  ];

  pythonImportsCheck = [ "gherkin" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/cucumber/gherkin/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Parser and compiler for the Gherkin language";
    homepage = "https://github.com/cucumber/gherkin/tree/main/python";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
