{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "maigret";
  version = "0.6.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "soxoj";
    repo = "maigret";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wAFzggRhTBm+VEYJJ17XO2ZifW/uW6THuOnHSRRA1Fw=";
  };

  pythonRelaxDeps = true;

  pythonRemoveDeps = [
    "future-annotations"
    "future"
    "PyPDF2"
    "six"
  ];

  build-system = with python3.pkgs; [ poetry-core ];

  dependencies =
    with python3.pkgs;
    [
      aiodns
      aiohttp
      aiohttp-socks
      alive-progress
      arabic-reshaper
      asgiref
      async-timeout
      attrs
      beautifulsoup4
      certifi
      chardet
      cloudscraper
      colorama
      curl-cffi
      flask
      html5lib
      idna
      jinja2
      lxml
      markupsafe
      mock
      multidict
      networkx
      platformdirs
      pycountry
      pypdf
      pysocks
      python-bidi
      pyvis
      requests
      requests-futures
      socid-extractor
      soupsieve
      stem
      torrequest
      tqdm
      typing-extensions
      webencodings
      xhtml2pdf
      xmind
      yarl
    ]
    ++ flask.optional-dependencies.async;

  nativeCheckInputs = with python3.pkgs; [
    pytest-httpserver
    pytest-asyncio
    pytestCheckHook
  ];

  pytestFlags = [
    # DeprecationWarning: There is no current event loop
    "-Wignore::DeprecationWarning"
  ];

  disabledTests = [
    # Tests require network access
    "test_check_features_manually_cloudflare"
    "test_check_features_manually_success"
    "test_detect_known_engine"
    "test_dialog_adds_site_negative"
    "test_dialog_adds_site_positive"
    "test_dialog_replace_site"
    "test_extract_ids_from_page"
    "test_import_aiohttp_cookies"
    "test_maigret_results"
    "test_pdf_report"
    "test_self_check_db_negative_enabled"
    "test_self_check_db_positive_enable"
    "test_twitter_graphql_probe_claimed_vs_unclaimed"
    # Assertion errors
    "test_argument_that_is_not_utf8_is_a_usage_error"
    "test_stdin_line_that_is_not_utf8_is_a_usage_error"
    "test_utf8_argument_with_accents_is_still_searched"
    "test_utf8_stdin_with_accents_is_still_searched"
    "test_cli_reports_the_settings_file_instead_of_crashing"
    # Sandbox issue
    "test_self_check_db"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # AsyncioProgressbarExecutor is slower on darwin than it should be,
    # Upstream issue: https://github.com/soxoj/maigret/issues/679
    "test_asyncio_progressbar_executor"
  ];

  # tests start local HTTP servers
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "maigret" ];

  meta = {
    description = "Tool to collect details about an username";
    homepage = "https://maigret.readthedocs.io";
    changelog = "https://github.com/soxoj/maigret/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      fab
      thtrf
    ];
  };
})
