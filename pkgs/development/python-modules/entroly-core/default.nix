{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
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
    rev = "entroly-v${finalAttrs.version}";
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

  postUnpack = ''
    export sourceRoot="source/entroly-core"
    chmod -R u+w "$sourceRoot"
  '';

  pythonImportsCheck = [ "entroly_core" ];

  doCheck = true;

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
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.guelakais ];
  };
})
