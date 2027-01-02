{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,
  rdkit,
}:

buildPythonPackage (finalAttrs: {
  pname = "selfies";
  version = "2.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "the-matter-lab";
    repo = "selfies";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XYMzMhu/lzgmk2ek2Wd8T6hCPK/cfTTim+Al+nxMuaE=";
  };

  build-system = [ setuptools ];

  dependencies = [ ];

  nativeCheckInputs = [
    pytestCheckHook
    rdkit
  ];

  postPatch =
    # Use dataset names as test IDs, as glob order differs between platforms
    ''
      substituteInPlace tests/test_on_datasets.py \
        --replace-fail \
          '@pytest.mark.parametrize("test_path", datasets)' \
          '@pytest.mark.parametrize("test_path", datasets, ids=lambda path: path.stem)'
    '';

  disabledTestPaths = [
    # AssertionError with RDKit 2026.09's new ring finder:
    # https://github.com/the-matter-lab/selfies/pull/139
    "tests/test_on_datasets.py::test_roundtrip_translation[hiv]"
  ];

  pythonImportsCheck = [ "selfies" ];

  meta = {
    description = "Robust representation of semantically constrained graphs, in particular for molecules in chemistry";
    homepage = "https://github.com/the-matter-lab/selfies";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ chemonke ];
  };
})
