{
  fetchFromGitHub,
  lib,
  buildPythonPackage,
  rustPlatform,
  pkg-config,
  pytestCheckHook,
  aws-lc,
}:

buildPythonPackage (finalAttrs: {
  pname = "secretspec";
  version = "0.22.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cachix";
    repo = "secretspec";
    tag = "v${finalAttrs.version}";
    hash = "sha256-87nFqYWoIu9G5gdzIkH/AsrF/cHDk6O4KG3UvFzduXw=";
  };

  buildAndTestSubdir = "secretspec-py";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    hash = "sha256-4i5JNtH/jpWtzfhp0+TkZCBkPbfLtTjmGG1mzJdy8zo=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  env.CARGO_TARGET_DIR = "./target";

  nativeCheckInputs = [
    pytestCheckHook
  ];

  preCheck = ''
    cd secretspec-py/tests
  '';

  # The installed wheel already contains the extension. The upstream conftest
  # rebuilds it with `maturin develop`, which is only needed for source trees.
  pytestFlags = [
    "--noconftest"
  ];

  pythonImportsCheck = [
    "secretspec"
  ];

  meta = {
    description = "Python bindings for SecretSpec, a declarative secrets manager";
    homepage = "https://github.com/cachix/secretspec";
    changelog = "https://github.com/cachix/secretspec/blob/main/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ berrij ];
  };
})
