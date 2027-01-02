{
  lib,
  buildPythonPackage,
  fetchPypi,
  rustPlatform,
  pkg-config,
  oniguruma,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "pdf-inspector";
  version = "1.27.0";
  pyproject = true;

  # The GitHub tag omits Cargo.lock; Maturin includes it in the PyPI sdist.
  src = fetchPypi {
    pname = "pdf_inspector";
    inherit (finalAttrs) version;
    hash = "sha256-nMZTZkZeoWBAOSfXamq/G5gNcz7LZFMednmpLS506rA=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-cYes6YqhWWb+QzMB96OvdQYaXSm3Oty7mzkUHFmBQyg=";
  };

  nativeBuildInputs = [
    pkg-config
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];
  buildInputs = [ oniguruma ];

  pythonImportsCheck = [ "pdf_inspector" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "PDF inspection, classification and text extraction for Python";
    homepage = "https://github.com/firecrawl/pdf-inspector";
    changelog = "https://github.com/firecrawl/pdf-inspector/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ banderlog ];
  };
})
