{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  cargo,
  rustPlatform,
  rustc,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "multi-demangle";
  version = "2.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "AppThreat";
    repo = "multi-demangle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-96KCPD796iXp+OZVW8DM7Twf0AibLfKMO6Tf4jC46e8=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-c/pFyeAZmmB4RaK3zs9AqMnQdQuoa7iy5AGT4U/HT7M=";
  };

  build-system = [
    cargo
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    rustc
  ];

  pythonImportsCheck = [
    "multi_demangle"
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "Demangling support for various languages and compilers";
    homepage = "https://github.com/AppThreat/multi-demangle";
    changelog = "https://github.com/AppThreat/multi-demangle/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
