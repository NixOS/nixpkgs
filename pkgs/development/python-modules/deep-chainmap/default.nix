{
  lib,
  buildPythonPackage,
  fetchPypi,
  flit-core,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "deep-chainmap";
  version = "0.2.0";
  pyproject = true;

  src = fetchPypi {
    pname = "deep_chainmap";
    inherit (finalAttrs) version;
    hash = "sha256-lrCg6GGxjq/Y3t1c1HpJuaP+XVvVrOcB5aVaem5E/I8=";
  };

  build-system = [ flit-core ];

  pythonRelaxBuildSystem = [ "flit-core" ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "deep_chainmap" ];

  # See the guide for more information: https://nixos.org/nixpkgs/manual/#chap-meta
  meta = {
    description = "Recursive subclass of ChainMap";
    homepage = "https://github.com/neutrinoceros/deep_chainmap";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rehno-lindeque ];
  };
})
