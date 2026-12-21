{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  hatch-vcs,
  hatchling,

  # dependencies
  awkward,
  cramjam,
  fsspec,
  numpy,
  packaging,

  # tests
  awkward-pandas,
  pandas,
  pytest-timeout,
  pytestCheckHook,
  rangehttpserver,
  scikit-hep-testdata,
  writableTmpDirAsHomeHook,
  xxhash,
}:

buildPythonPackage (finalAttrs: {
  pname = "uproot";
  version = "5.7.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scikit-hep";
    repo = "uproot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XxSPZ/XeogozwthHRDM4szgVIf5yf5Iqg/fopnuBnDM=";
  };

  # shutil.copy preserves the read-only permissions of the test files from the nix store,
  # which then cannot be opened in update mode.
  postPatch = ''
    substituteInPlace \
      tests/test_1687_rntuple_update.py \
      tests/test_1690_ttree_inplace.py \
      tests/test_1764_add_branches_jagged.py \
      tests/test_1827_fix_writing.py \
      tests/test_1833_cov_writing_writable.py \
      --replace-fail \
        "shutil.copy(" \
        "shutil.copyfile("
  '';

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    awkward
    cramjam
    fsspec
    numpy
    packaging
    xxhash
  ];

  nativeCheckInputs = [
    awkward-pandas
    pandas
    pytest-timeout
    pytestCheckHook
    rangehttpserver
    scikit-hep-testdata
    writableTmpDirAsHomeHook
  ];

  disabledTests = [
    # Tests that try to download files
    "test_descend_into_path_classname_of"
    "test_fallback"
    "test_fsspec_cache_http"
    "test_fsspec_cache_http_directory"
    "test_fsspec_chunks"
    "test_fsspec_globbing_http"
    "test_http"
    "test_http_fallback_workers"
    "test_http_multipart"
    "test_http_port"
    "test_http_size"
    "test_http_size_port"
    "test_http_workers"
    "test_issue176"
    "test_issue176_again"
    "test_issue_1054_filename_colons"
    "test_no_multipart"
    "test_open_fsspec_github"
    "test_open_fsspec_http"
    "test_pickle_roundtrip_http"

    # Cyclic dependency with dask-awkward
    "test_dask_duplicated_keys"
    "test_decompression_executor_for_dask"
    "test_decompression_threadpool_executor_for_dask"
  ];

  disabledTestPaths = [
    # Tests that try to download files
    "tests/test_0066_fix_http_fallback_freeze.py"
    "tests/test_0220_contiguous_byte_ranges_in_http.py"
    "tests/test_1610_read_TMatrixTSym_from_ttree.py"
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "uproot" ];

  meta = {
    description = "ROOT I/O in pure Python and Numpy";
    homepage = "https://github.com/scikit-hep/uproot";
    changelog = "https://github.com/scikit-hep/uproot/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ veprbl ];
  };
})
