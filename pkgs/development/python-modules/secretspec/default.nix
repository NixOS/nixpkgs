{
  fetchFromGitHub,
  lib,
  buildPythonPackage,
  rustPlatform,
  cmake,
  llvmPackages,
  pkg-config,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "secretspec";
  version = "0.22.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cachix";
    repo = "secretspec";
    tag = "v${version}";
    hash = "sha256-87nFqYWoIu9G5gdzIkH/AsrF/cHDk6O4KG3UvFzduXw=";
  };

  sourceRoot = "${src.name}/secretspec-py";
  cargoRoot = "..";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit
      pname
      version
      src
      sourceRoot
      cargoRoot
      ;
    hash = "sha256-4i5JNtH/jpWtzfhp0+TkZCBkPbfLtTjmGG1mzJdy8zo=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    rustPlatform.bindgenHook
    cmake
    pkg-config
  ];

  buildInputs = [
    llvmPackages.libclang.lib
  ];

  dontUseCmakeConfigure = true;

  env.CARGO_TARGET_DIR = "./target";

  preBuild = ''
    unset AWS_LC_SYS_USE_SYSTEM
  '';

  nativeCheckInputs = [
    pytestCheckHook
  ];

  preCheck = ''
    cd tests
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
    description = "Python bindings for SecretSpec, a declarative secrets manager.";
    homepage = "https://github.com/cachix/secretspec";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ berrij ];
    platforms = lib.platforms.all;
  };
}
