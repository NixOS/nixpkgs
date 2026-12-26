{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  # build-system
  rustPlatform,

  # passthru
  nix-update-script,

  # tests
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "entroly-core";
  version = "1.0.93";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "juyterman1000";
    repo = "entroly";
    tag = "entroly-v${finalAttrs.version}";
    hash = "sha256-T5hYoVW/h8kkJCfZPhNnoA4r23MdGQu2A1K+cPwhAGk=";
  };

  build-system = (
    with rustPlatform;
    [
      cargoSetupHook
      maturinBuildHook
    ]
  );

  cargoDeps = rustPlatform.fetchCargoVendor {
    src = "${finalAttrs.src}/entroly-core";
    pname = "${finalAttrs.pname}-vendor";
    hash = "sha256-27POt6W2+ii8fCbp4pZhu3Z/M55xBIFOVsrNFvaZ10o=";
  };

  sourceRoot = "${finalAttrs.src.name}/entroly-core";

  postUnpack = ''
    chmod -R u+w ${finalAttrs.sourceRoot}
  '';

  pythonImportsCheck = [ "entroly_core" ];

  nativeCheckInputs = [ pytestCheckHook ];

  enabledTestPaths = [ "${finalAttrs.src}/entroly-core/tests/" ];

  enabledTests = [ "test" ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^entroly-v(.*)$"
      ];
    };
  };

  meta = {
    description = "Information-theoretic context optimization for AI coding agents";
    homepage = "https://github.com/juyterman1000/entroly/entroly-core";
    changelog = "https://github.com/juyterman1000/entroly/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.guelakais ];
  };
})
