{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cargo,
  rustc,
  rustPlatform,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyfulgur";
  version = "0.41.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "fulgur-rs";
    repo = "fulgur";
    tag = "v${finalAttrs.version}";
    hash = "sha256-984DZa9rlrmw2lnQcD0pFtilObiHqAYEMAnvf1dV6eI=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-8TDiqAkN/+AWABTJLPHaivN7IOprQXqe8xICC6RTavE=";
  };

  buildAndTestSubdir = "crates/pyfulgur";

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    cargo
    rustc
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  enabledTestPaths = [ "crates/pyfulgur/tests" ];

  pythonImportsCheck = [ "pyfulgur" ];

  meta = {
    description = "Python bindings for fulgur, an offline HTML/CSS to PDF converter";
    homepage = "https://github.com/fulgur-rs/fulgur";
    changelog = "https://github.com/fulgur-rs/fulgur/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ bohreromir ];
  };
})
