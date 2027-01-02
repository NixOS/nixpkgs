{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  nix-update-script,
  php,
  sslscan,
  python3Packages,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "wapiti3";
  version = "3.3.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "wapiti-scanner";
    repo = "wapiti";
    tag = finalAttrs.version;
    hash = "sha256-H3SqWMdx4e2/5t1yosaVVq7zB2quA+LnWw1ol9mRV1A=";
  };

  # Backport Swagger 0.3.x support from upstream master.
  patches = [
    # fix(swagger): send array items of header parameters as text
    (fetchpatch {
      name = "swagger-array-items.patch";
      url = "https://github.com/wapiti-scanner/wapiti/commit/2fb76aa8d69a45e42f6d9190aa2ec0a410274138.patch";
      includes = [
        "wapitiCore/parsers/swagger.py"
        "tests/parsers/test_swagger_parser.py"
      ];
      hash = "sha256-PC8KNBLKt/iCXpEK8Zt1WGErNhb3wRJkeE5U4LXaXOA=";
    })
    # fix(swagger): send multipart/form-data bodies as such
    (fetchpatch {
      name = "swagger-multipart.patch";
      url = "https://github.com/wapiti-scanner/wapiti/commit/3efaf50f5d79c0754add5fb086671785477be1f8.patch";
      includes = [
        "pyproject.toml"
        "wapitiCore/parsers/swagger.py"
        "tests/parsers/test_swagger_parser.py"
        "tests/parsers/test_swagger_parser_enctype.py"
      ];
      hash = "sha256-foxAgjiuQouIqsGHEdNJZ7/SACeAtSR9shrmAmOzx/0=";
    })
    # fix(swagger): require wapiti-swagger 0.3.1
    (fetchpatch {
      name = "swagger-require-0.3.1.patch";
      url = "https://github.com/wapiti-scanner/wapiti/commit/d02e2769909b3cf089c2fbb6dbf4a7931626a92a.patch";
      includes = [ "pyproject.toml" ];
      hash = "sha256-vwW+IBYloKckJbZeCDu9J+wjrfRMKV+CHaJtbp1Yps4=";
    })
    # fix(swagger): send an accepted value for enum and const parameters
    (fetchpatch {
      name = "swagger-accepted-values.patch";
      url = "https://github.com/wapiti-scanner/wapiti/commit/00d2f947accfee3aea1ee44176a2f30cc3fe7408.patch";
      includes = [
        "wapitiCore/parsers/swagger.py"
        "tests/parsers/test_swagger_parser.py"
      ];
      hash = "sha256-4U2Bod+swuoxyPCiItExYqc3jY00KuuJIFllXVhonEU=";
    })
    # fix(swagger): accept non-ASCII values in header parameters
    (fetchpatch {
      name = "swagger-non-ascii-headers.patch";
      url = "https://github.com/wapiti-scanner/wapiti/commit/b637fd695b1418a07cd02dae0a59b0b6ac28b3d1.patch";
      includes = [
        "wapitiCore/parsers/swagger.py"
        "tests/parsers/test_swagger_parser.py"
        "tests/web/test_request_target.py"
      ];
      hash = "sha256-t6TPyhmjNMDIyhdKCd9L7K9xOsJWMgEQlF0l7xA4DtQ=";
    })
  ];

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    aiosqlite
    beautifulsoup4
    brotli
    cryptography
    dnspython
    h11
    httpcore
    httpx
    httpx-ntlm
    idna
    mako
    packaging
    playwright
    socksio
    sqlalchemy
    tld
    wapiti-swagger
  ];

  __darwinAllowLocalNetworking = true;

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ sslscan ])
  ];

  nativeCheckInputs =
    with python3Packages;
    [
      respx
      pytest-asyncio
      pytest-cov-stub
      pytestCheckHook
    ]
    ++ [
      php
      sslscan
      writableTmpDirAsHomeHook
    ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  doInstallCheck = true;

  disabledTestMarks = [
    # Download external databases
    "internet"
  ];

  disabledTestPaths = [
    # Require a Playwright browser
    "tests/attack/test_mod_cms.py::test_fetch_source_files"
    "tests/attack/test_mod_cms.py::test_fetch_source_files_typo3"
    "tests/attack/test_mod_cms.py::test_magento_multi_version_detected"
    "tests/attack/test_mod_cms.py::test_magento_version_detected"
    "tests/web/test_headless_click.py"
    "tests/web/test_headless_forms.py"

    # Require DNS resolution
    "tests/attack/test_mod_log4shell.py::test_attack_unifi"
    "tests/attack/test_mod_log4shell.py::test_verify_dns"
    "tests/attack/test_mod_takeover.py::test_ns_takeover"
    "tests/attack/test_mod_takeover.py::test_unregistered_cname"

    # Assertion failures with the current PHP version
    "tests/attack/test_mod_file.py::test_loknop_lfi_to_rce"
    "tests/attack/test_mod_xxe.py::test_direct_param"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # PermissionError: [Errno 13] Permission denied: '/tmp/crawl.db'
    "tests/web/test_persister.py"
  ];

  pythonImportsCheck = [ "wapitiCore" ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Web application vulnerability scanner";
    longDescription = ''
      Wapiti allows you to audit the security of your websites or web applications.
      It performs "black-box" scans (it does not study the source code) of the web
      application by crawling the webpages of the deployed webapp, looking for
      scripts and forms where it can inject data. Once it gets the list of URLs,
      forms and their inputs, Wapiti acts like a fuzzer, injecting payloads to see
      if a script is vulnerable.
    '';
    homepage = "https://wapiti-scanner.github.io/";
    changelog = "https://github.com/wapiti-scanner/wapiti/blob/${finalAttrs.src.tag}/doc/ChangeLog_Wapiti";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "wapiti";
  };
})
