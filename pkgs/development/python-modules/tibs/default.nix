{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  pkg-config,
  rustc,
  zstd,
  bitarray,
  build,
  hypothesis,
  pyright,
  pytestCheckHook,
  pytest-benchmark,
}:

buildPythonPackage (finalAttrs: {
  pname = "tibs";
  version = "2.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scott-griffiths";
    repo = "tibs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TXcB+tUYrC3YGoWMbR2ECsyW7anjrg3ozZFYK662cXw=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-/3WpmJ8DZm9t1cUO7pb2D4nsLgpNDleB3aaSxvvtyQI=";
  };

  build-system = [
    pkg-config
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  buildInputs = [
    zstd
  ];

  pythonImportsCheck = [ "tibs" ];

  nativeCheckInputs = [
    hypothesis
    pytestCheckHook
  ];

  disabledTestPaths = [
    "tests/test_benchmarks.py"
  ];

  meta = {
    changelog = "https://github.com/scott-griffiths/tibs/releases/tag/${finalAttrs.src.tag}";
    description = "Sleek Python library for binary data: fast bit arrays, bitfields and bitsets";
    homepage = "https://github.com/scott-griffiths/tibs";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
