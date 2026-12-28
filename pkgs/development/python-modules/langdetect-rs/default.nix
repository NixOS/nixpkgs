{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  hypothesis,
  langdetect,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "langdetect-rs";
  version = "0.1.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "SyntaxSpirits";
    repo = "langdetect-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X/HnA3Kf+20RY7hL7ba6IH+CKtkkxSZ3UVBAvUHts5Y=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-bO9BF+4G+jbT1u3RNxns01esHZgrVKUfgalJfdPvN70=";
  };

  buildAndTestSubdir = "bindings/python";

  nativeBuildInputs = [ rustPlatform.cargoSetupHook ];

  build-system = [ rustPlatform.maturinBuildHook ];

  nativeCheckInputs = [
    hypothesis
    langdetect
    pytestCheckHook
  ];

  enabledTestPaths = [ "bindings/python/tests" ];

  pythonImportsCheck = [ "langdetect_rs" ];

  meta = {
    description = "Drop-in replacement for langdetect implemented in Rust";
    homepage = "https://github.com/SyntaxSpirits/langdetect-rs";
    changelog = "https://github.com/SyntaxSpirits/langdetect-rs/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kholdrex ];
  };
})
