{
  lib,
  beautifulsoup4,
  buildPythonPackage,
  click,
  fetchFromGitHub,
  hatchling,
  meteorjson,
  pyprojectVersionPatchHook,
  pytestCheckHook,
  pyyaml,
  requests,
  schema,
}:

buildPythonPackage (finalAttrs: {
  pname = "policy-sentry";
  version = "0.17.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "salesforce";
    repo = "policy_sentry";
    tag = finalAttrs.version;
    hash = "sha256-Jr5kTePbXFYMWswiOjHIwDzh6KExAXnIJZHTm6AsuHE=";
  };

  pythonRelaxDeps = [ "beautifulsoup4" ];

  build-system = [ hatchling ];

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  dependencies = [
    beautifulsoup4
    click
    meteorjson
    pyyaml
    requests
    schema
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "policy_sentry" ];

  meta = {
    description = "Python module for generating IAM least privilege policies";
    homepage = "https://github.com/salesforce/policy_sentry";
    changelog = "https://github.com/salesforce/policy_sentry/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "policy_sentry";
  };
})
