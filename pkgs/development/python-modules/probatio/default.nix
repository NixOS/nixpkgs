{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hypothesis,
  mashumaro,
  nix-update-script,
  openapi-schema-validator,
  pyprojectVersionPatchHook,
  pytest-cov-stub,
  pytestCheckHook,
  syrupy,
  voluptuous-openapi,
  voluptuous-serialize,
  voluptuous,
}:

buildPythonPackage (finalAttrs: {
  pname = "probatio";
  version = "0.13.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "frenck";
    repo = "probatio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FgPFlOrLjLNypg+uj7PXrIjQkSeqxWyXhy2EqpBnNOo=";
  };

  build-system = [ hatchling ];

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  nativeCheckInputs = [
    hypothesis
    mashumaro
    openapi-schema-validator
    pytest-cov-stub
    pytestCheckHook
    syrupy
    voluptuous
    voluptuous-openapi
    voluptuous-serialize
  ];

  pythonImportsCheck = [ "probatio" ];

  disabledTestPaths = [
    # broken by https://github.com/NixOS/nixpkgs/pull/608223
    "tests/test_fuzz_engine.py::test_matches_voluptuous"
  ];

  meta = {
    description = "Data validation library for Python";
    homepage = "https://github.com/frenck/probatio";
    changelog = "https://github.com/frenck/probatio/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})
