{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  cargo,
  rustc,
  rustPlatform,
  setuptools,
  setuptools-rust,
  unittestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "fastbencode";
  version = "0.3.12";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "breezy-team";
    repo = "fastbencode";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LJtGFpmpP3OmRKZp4HUIlLXzpQpP7/bhvVXPR1Ihz6I=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-q936+CAqDxrzAo39lDBi4bEJCqtn+hmcrWQiep537os=";
  };

  nativeBuildInputs = [
    cargo
    rustPlatform.cargoSetupHook
    rustc
  ];

  build-system = [
    setuptools
    setuptools-rust
  ];

  pythonImportsCheck = [ "fastbencode" ];

  nativeCheckInputs = [ unittestCheckHook ];

  # Avoid shadowing the installed package, which has the compiled extension
  preCheck = ''
    rm -r fastbencode
  '';

  meta = {
    description = "Fast implementation of bencode";
    homepage = "https://github.com/breezy-team/fastbencode";
    changelog = "https://github.com/breezy-team/fastbencode/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
