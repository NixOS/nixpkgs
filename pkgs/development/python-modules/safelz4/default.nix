{
  lib,
  fetchFromGitHub,
  cargo,
  rustPlatform,
  rustc,
  buildPythonPackage,

  # testing
  pytestCheckHook,
  xxhash,
}:

buildPythonPackage (finalAttrs: {
  pname = "safelz4";
  version = "0.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "LVivona";
    repo = "safelz4";
    tag = "v${finalAttrs.version}";
    hash = "sha256-f9NSeY49jmurNbaxl9wH12Y1KeZxitIYerpUJXXHznk=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-K+DGRk1fWmEAWG2vtNQNSBNXX7vsVxSh0mZy7vQ/nNU=";
  };

  build-system = [
    cargo
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    rustc
  ];

  nativeCheckInputs = [
    pytestCheckHook
    xxhash
  ];

  preCheck = ''
    export PATH=$out/bin:$PATH
  '';

  pythonImportsCheck = [
    "safelz4"
  ];

  meta = {
    description = "Python bindings for lz4_flex, the fastest pure-Rust implementation of the LZ4 compression algorithm";
    homepage = "https://github.com/LVivona/safelz4";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nim65s ];
    mainProgram = "slz4";
  };
})
