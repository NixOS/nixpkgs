{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "nh3";
  version = "0.3.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "messense";
    repo = "nh3";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FXtVtnugEG3NIx2ljOENLSX6gR42XDvPs/PX/GfK6zo=";
  };

  build-system = with rustPlatform; [
    maturinBuildHook
    cargoSetupHook
  ];

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-g1q3o7sjzgiUy/ayuHvIR+rJ5bCeArbYhg1bBaQe+3c=";
  };

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pythonImportsCheck = [ "nh3" ];

  meta = {
    description = "Python binding to Ammonia HTML sanitizer Rust crate";
    homepage = "https://github.com/messense/nh3";
    changelog = "https://github.com/messense/nh3/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      happysalada
      erictapen
    ];
  };
})
