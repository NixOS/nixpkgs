{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  rustc,
  pytestCheckHook,
  pytest-asyncio,
  trustme,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "httpunk";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gi0baro";
    repo = "httpunk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-z2Ylqhu1+3cQjSJ6E5gd5MvPaFs4MN05trge/FyK4Ag=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-fo7Z2AVGIKa0ylS4H0PnYVHee/pe8xBPgj5zxUUp1zo=";
  };

  build-system = [
    cargo
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
    rustc
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
    trustme
  ];

  preCheck = ''
    rm -rf httpunk/
  '';

  pythonImportsCheck = [
    "httpunk"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "The Rust HTTP library for Python";
    homepage = "https://github.com/gi0baro/httpunk";
    changelog = "https://github.com/gi0baro/httpunk/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ pbsds ];
  };
})
