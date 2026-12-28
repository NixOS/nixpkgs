{
  lib,
  archinfo,
  arpy,
  buildPythonPackage,
  cart,
  cffi,
  fetchFromGitHub,
  minidump,
  pefile,
  pyelftools,
  pytestCheckHook,
  pyvex,
  pyxbe,
  pyxdia,
  setuptools,
  sortedcontainers,
  uefi-firmware,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "cle";
  # Keep angr-management, angr, archinfo, cle, and pyvex in sync.
  # nixpkgs-update: no auto update
  version = "10.0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "cle";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lS/evB2tjMnPFKS4dNVkKT5yjZ2aU3iGcrIQDtPg0hM=";
  };

  pythonRelaxDeps = [ "arpy" ];

  # pyxdia bundles Microsoft's unfree DIA runtime, so keep PDB support opt-in.
  pythonRemoveDeps = [ "pyxdia" ];

  build-system = [ setuptools ];

  dependencies = [
    archinfo
    arpy
    cart
    minidump
    pefile
    pyelftools
    pyvex
    pyxbe
    sortedcontainers
    uefi-firmware
  ];

  optional-dependencies.pdb = [ pyxdia ];

  nativeCheckInputs = [
    cffi
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  preCheck = ''
    ln -s ${finalAttrs.passthru.binaries} ../binaries
  '';

  passthru.binaries = fetchFromGitHub {
    owner = "angr";
    repo = "binaries";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dzj0OFmZNvLaHM8wG7K2l/hE/syNIKppgnhZq0gp0zk=";
  };

  disabledTests = [
    # Require the optional unfree pyxdia dependency.
    "test_debug_symbol_paths_flat_layout"
    "test_debug_symbol_paths_multiple_paths"
    "test_debug_symbol_paths_nonexistent_path"
    "test_debug_symbol_paths_symbol_store_layout"
    "test_pdb"
    # Missing file
    "test_relocatable_object_empty"
    "test_arm"
    "test_line_program_file"
  ];

  pythonImportsCheck = [ "cle" ];

  meta = {
    description = "Python loader for many binary formats";
    homepage = "https://github.com/angr/cle";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      connornelson
      fab
      MishowHD
    ];
  };
})
