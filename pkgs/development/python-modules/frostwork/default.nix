{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  pytestCheckHook,
  rustPlatform,
  typing-extensions,
}:

buildPythonPackage (finalAttrs: {
  pname = "frostwork";
  version = "0.2.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scrapy";
    repo = "frostwork";
    tag = finalAttrs.version;
    hash = "sha256-3MSNwwn9VJlGnPk9xKHuedblaDONOEdQ0GualN9Mz6Q=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-NmL0U9j5GMuRJdv9EFSSz6Ynlw1Al11YcB7WH8wVVco=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  dependencies = [
    typing-extensions
  ];

  pythonImportsCheck = [ "frostwork" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  disabledTestPaths = [
    # recursive dependency on parsel
    "tests/test_migration.py"
    "tests/test_composition.py"
    # depends on unpackaged web_poet
    "tests/test_python.py"
    "tests/test_audit_context.py::test_scan_covers_every_public_field_modifier"
  ];

  meta = {
    changelog = "https://github.com/scrapy/frostwork/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Streaming HTML parser: CSS/XPath selectors answered in one pass over the page, with no fallback";
    homepage = "https://github.com/scrapy/frostwork";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
