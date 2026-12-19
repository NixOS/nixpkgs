{
  lib,
  av,
  buildPythonPackage,
  cryptography,
  fetchFromGitHub,
  ffmpeg,
  paho-mqtt,
  pillow,
  pycryptodome,
  pytestCheckHook,
  python,
  requests,
  setuptools,
  tzdata,
  xmltodict,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyezvizapi";
  version = "2.8.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "RenierM26";
    repo = "pyEzvizApi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PKJvAnFVlkF8mosTYNmB9uekWPp59bYJaivaaWs8HCw=";
  };

  postPatch = ''
    substituteInPlace tests/cli/test_cli.py tests/streaming/local/test_local_stream_{media,idmx}.py \
      --replace-fail '#!/usr/bin/env python3' '#!${python.interpreter}'
  '';

  build-system = [ setuptools ];

  dependencies = [
    cryptography
    paho-mqtt
    pycryptodome
    requests
    tzdata
    xmltodict
  ];

  optional-dependencies = {
    images = [ pillow ];
    streaming = [ av ];
  };

  pythonImportsCheck = [ "pyezvizapi" ];

  nativeCheckInputs = [
    ffmpeg
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  disabledTests = [
    "test_close_releases_backpressure_from_a_full_child_pipe"
    # runs sys.executable
    "test_complete_export_surface_and_cli_parser_load_without_optional_runtimes"
    "test_reap_kills_surviving_output_descendants_even_when_leader_exits"
    # rewrites sys.path
    "test_implementation_can_be_imported_first_in_a_fresh_interpreter"
    # ffmpeg fails
    "test_native_timing_remux_preserves_variable_video_and_missing_aac"
    # OSError: [Errno 95] Operation not supported
    "test_shared_atomic_replace_preserves_existing_permissions"
    "test_shared_atomic_replace_preserves_symlink_target"
    "test_shared_replacement_copies_ownership_before_mode"
    "test_shared_replacement_preserves_xattrs_or_leaves_original"
    "test_shared_replacement_restores_posix_acl_after_mode"
  ];

  meta = {
    description = "Python interface for Ezviz cameras";
    homepage = "https://github.com/RenierM26/pyEzvizApi";
    changelog = "https://github.com/RenierM26/pyEzvizApi/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dotlambda ];
    mainProgram = "pyezviz";
  };
})
