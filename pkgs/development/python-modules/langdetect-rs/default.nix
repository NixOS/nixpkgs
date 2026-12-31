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
  version = "0.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "SyntaxSpirits";
    repo = "langdetect-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LMgpcUr7Nplkb1q6UHSthcqoS745LX+ULAwkNCMXIRo=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-byclVrvUStLfSd78hlvFbVyi852o0FC5z9uOS9pcIdw=";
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
