{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  rustPlatform,
}:

buildPythonPackage rec {
  pname = "rpds-py";
  version = "2026.12.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "crate-py";
    repo = "rpds";
    tag = "v${version}";
    hash = "sha256-YiBXvEEqIqctOCvXMRBlCy/BgqrXriA6H2D4WxmSLos=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-RbbI1B+NIN6Uz6K74RVT8qZSgPLHMZlX8nA8aDUg8aI=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "rpds" ];

  meta = {
    changelog = "https://github.com/crate-py/rpds/releases/tag/v${version}";
    description = "Python bindings to Rust's persistent data structures";
    homepage = "https://github.com/crate-py/rpds";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
