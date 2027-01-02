{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pyprojectVersionPatchHook,
  stdenv,

  # build-system
  setuptools,

  # dependencies
  asn1crypto,
  cryptography,
  lxml,
  pyhanko-certvalidator,
  requests,
  tzlocal,

  # optional-dependencies
  fonttools,
  uharfbuzz,
  pillow,
  python-barcode,
  python-pkcs11,
  aiohttp,
  xsdata,
  qrcode,

  # tests
  certomancer,
  freezegun,
  pytest-aiohttp,
  pytestCheckHook,
  python-pae,
  requests-mock,
  signxml,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyhanko";
  version = "0.38.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "MatthiasValvekens";
    repo = "pyHanko";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OptwAr9B7WTPwvm5IEW4pkj9Yh/12acHZeNPjYvLV8M=";
  };

  sourceRoot = "${finalAttrs.src.name}/pkgs/pyhanko";

  postPatch = ''
    substituteInPlace src/pyhanko/version/__init__.py \
      --replace-fail "0.0.0.dev1" "${finalAttrs.version}" \
      --replace-fail "(0, 0, 0, 'dev1')" "tuple(\"${finalAttrs.version}\".split(\".\"))"
  '';

  build-system = [ setuptools ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  dependencies = [
    asn1crypto
    cryptography
    lxml
    pyhanko-certvalidator
    tzlocal
    aiohttp
  ];

  optional-dependencies = {
    opentype = [
      fonttools
      uharfbuzz
    ];
    image-support = [
      pillow
      python-barcode
    ];
    pkcs11 = [ python-pkcs11 ];
    etsi = [
      xsdata
      signxml
    ];
    qr = [ qrcode ];
    requests = [ requests ];
  };

  nativeCheckInputs = [
    aiohttp
    certomancer
    freezegun
    pytest-aiohttp
    pytestCheckHook
    python-pae
    requests-mock
    finalAttrs.passthru.testData
    signxml
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  disabledTestPaths = [
    # ModuleNotFoundError: No module named 'csc_dummy'
    "tests/test_csc.py"
  ];

  disabledTests = [
    # Most of the test require working with local certificates,
    # contacting OSCP or performing requests
    "test_generic_data_sign_legacy"
    "test_generic_data_sign"
    "test_cms_v3_sign"
    "test_detached_cms_with_self_reported_timestamp"
    "test_detached_cms_with_tst"
    "test_detached_cms_with_content_tst"
    "test_detached_cms_with_wrong_content_tst"
    "test_detached_with_malformed_content_tst"
    "test_noop_attribute_prov"
    "test_detached_cades_cms_with_tst"
    "test_read_qr_config"
    "test_no_changes_policy"
    "test_bogus_metadata_manipulation"
    "test_tamper_sig_obj"
    "test_signed_file_diff_proxied_objs"
    "test_pades_revinfo_live"
    "test_diff_fallback_ok"
    "test_no_diff_summary"
    "test_ocsp_embed"
    "test_ts_fetch_aiohttp"
    "test_ts_fetch_requests"
  ];

  # oscrypto reads the macOS system trust store through the Security framework,
  # which fails in the sandbox; like the Linux sandbox, use no system roots
  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    cat > conftest.py <<EOF
    import oscrypto.trust_list
    oscrypto.trust_list.extract_from_system = lambda *args, **kwargs: []
    EOF
  '';

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "pyhanko" ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
    testData = buildPythonPackage {
      pname = "common-test-utils";
      inherit (finalAttrs) version src;
      pyproject = true;

      sourceRoot = "${finalAttrs.src.name}/internal/common-test-utils";
      # Include the test pdf/xml files etc. in the build output
      postPatch = ''
        echo "graft src/pyhanko_testing_commons/test_data" > MANIFEST.in
      '';

      build-system = [ setuptools ];

      nativeBuildInputs = [
        pyprojectVersionPatchHook
      ];

      dependencies = [
        certomancer
        pyhanko-certvalidator
        requests-mock
      ];

      pythonRemoveDeps = [ "pyhanko" ];
    };
  };

  meta = {
    description = "Sign and stamp PDF files";
    homepage = "https://github.com/MatthiasValvekens/pyHanko";
    changelog = "https://github.com/MatthiasValvekens/pyHanko/blob/${finalAttrs.src.tag}/docs/changelog.rst#pyhanko";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.antonmosich ];
  };
})
