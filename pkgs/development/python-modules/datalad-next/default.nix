{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # nativeBuildInputs
  gitMinimal,

  # build-system
  hatch-vcs,
  hatchling,

  # dependencies
  annexremote,
  datalad-core,
  datasalad,
  humanize,
  more-itertools,

  # optional-dependencies
  # httpsupport:
  requests,
  requests-toolbelt,

  # tests
  git-annex,
  openssh,
  psutil,
  pytestCheckHook,
  unzip,
  webdavclient3,
  writableTmpDirAsHomeHook,
  pythonAtLeast,
}:

buildPythonPackage {
  pname = "datalad-next";
  version = "1.6.0-unstable-2026-11-11";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "datalad";
    repo = "datalad-next";
    rev = "0bd61817041b4be298055fa687a0b82c8231a3ad";
    hash = "sha256-uuLempOqrEVuDkb8Bzut+kjH27NdRK0vpXDoPZmcNsY=";
  };

  # add "flaky" as marker, since `strict-markers` is enabled
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail \
        '"without_http_proxy",' \
        '"without_http_proxy",  "flaky",'
  '';

  nativeBuildInputs = [
    gitMinimal
  ];

  env.SETUPTOOLS_SCM_PRETEND_VERSION = "1.6.0";

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    annexremote
    datalad-core
    datasalad
    humanize
    more-itertools
  ];

  optional-dependencies = {
    httpsupport = [
      requests
      requests-toolbelt
    ];
  };

  nativeCheckInputs = [
    datalad-core
    git-annex
    openssh
    psutil
    pytestCheckHook
    unzip
    webdavclient3
    writableTmpDirAsHomeHook
  ];

  pytestFlags = [
    "-Wignore::DeprecationWarning"
  ];

  disabledTests = [
    # remotes available after datalad-next install (through `console_scripts`), but not yet in $PATH during test
    "test_annex_remote"
    "test_annex_remote_autorepush"
    "test_archivist_retrieval"
    "test_archivist_retrieval_legacy"
    "test_export_remote"
    "test_export_remote_autorepush"
    "test_replace_add_archive_content"
    "test_submodule_url"
    "test_typeweb_annex"
    "test_typeweb_annex_uncompressed"
    "test_typeweb_export"
    "test_uncurl"
    "test_uncurl_addurl_unredirected"
    "test_uncurl_progress_reporting_to_annex"
    "test_uncurl_remove"
    "test_uncurl_ria_access"
    "test_uncurl_store"
    "test_uncurl_testremote"

    # hardcoded /bin path
    "test_auto_if_wanted_data_transfer_path_restriction"

    # Test require internet access
    "test_auto_data_transfer"
    "test_compressed_file_stay_compressed"
    "test_delete_method"
    "test_delete_timeout"
    "test_download_404"
    "test_download_auth_after_redirect"
    "test_download_basic_auth"
    "test_download_bearer_token_auth"
    "test_download_digest_auth"
    "test_download_explicit_credential"
    "test_download_new_bearer_token"
    "test_download_new_bearer_token_nosave"
    "test_download_no_credential_leak_to_http"
    "test_http_url_operations"
    "test_iter_tar"
    "test_ls_file_collection_tarfile"
    "test_open"
    "test_push_wanted"
    "test_tararchive_basics"
    "test_tararchive_contain"
    "test_tararchive_iterator"
    "test_transparent_decompression"

  ]
  ++ lib.optionals (pythonAtLeast "3.13") [
    # RuntimeError
    "test_tree_with_broken_symlinks"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # /etc/passwd is unreadable and /etc/shells is absent in the Darwin sandbox
    "test_download_local_bash"
    "test_upload_local_bash"
    "test_upload_local_bash_error"
    "test_download_length_error"
    "test_download_error"
  ];

  # Tests use ports on localhost
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "datalad_next" ];

  meta = {
    description = "DataLad extension with a staging area for additional functionality, or for improved performance and user experience";
    changelog = "https://github.com/datalad/datalad-next/blob/main/CHANGELOG.md";
    homepage = "https://github.com/datalad/datalad-next";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ gador ];
  };
}
