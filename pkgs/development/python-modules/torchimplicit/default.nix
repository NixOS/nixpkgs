{
  lib,
  buildPythonPackage,
  torchlensmaker,

  # build-system
  uv-build,

  # dependencies
  torch,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "torchimplicit";
  version = "0.1.0";
  pyproject = true;

  inherit (torchlensmaker)
    src
    ;

  sourceRoot = "${finalAttrs.src.name}/torchimplicit";

  pythonRelaxBuildSystem = [ "uv_build" ];

  build-system = [
    uv-build
  ];

  dependencies = [
    torch
  ];

  pythonImportsCheck = [
    "torchimplicit"
  ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    description = "Implicit 2D and 3D surfaces in PyTorch";

    inherit (torchlensmaker.meta)
      homepage
      changelog
      license
      maintainers
      teams
      ;
  };
})
