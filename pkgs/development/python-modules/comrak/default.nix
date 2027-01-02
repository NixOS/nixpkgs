{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  rustPlatform,
}:

buildPythonPackage (finalAttrs: {
  pname = "comrak";
  version = "0.0.16";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "lmmx";
    repo = "comrak";
    tag = "py-${finalAttrs.version}";
    hash = "sha256-W2cZvE1zP+moM6q/LsGzWTdR7oXyoKmY4cnyyhU3CcA=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-FVburduePJwF8CdaEo0gn7wVqJUDJwYX7QOngPal/fw=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  pythonImportsCheck = [
    "comrak"
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "Python bindings for the Comrak Rust library, a fast CommonMark/GFM parser";
    homepage = "https://github.com/lmmx/comrak";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
