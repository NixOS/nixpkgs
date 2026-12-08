{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "cloudsmith-cli";
  version = "1.32.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cloudsmith-io";
    repo = "cloudsmith-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1TcEclMFldAJ+id5pu271Ag6Nf6EdcKE48yg9Y4cD0s=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'setuptools==84.2.1' 'setuptools' \
      --replace-fail 'wheel==0.48.0' 'wheel'
  '';

  build-system = with python3Packages; [
    setuptools
    wheel
  ];

  dependencies = with python3Packages; [
    certifi
    click
    click-configfile
    click-didyoumean
    click-spinner
    cloudsmith-api
    cryptography
    json5
    keyring
    keyrings-alt
    keyrings-cryptfile
    mcp
    pydantic-settings
    pyjwt
    python-toon
    requests
    requests-toolbelt
    rich
    semver
    sentry-sdk
    starlette
    tomlkit
    urllib3
  ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    pytest-cov-stub
    freezegun
    httpretty
    boto3
    google-auth
  ];

  pythonImportsCheck = [
    "cloudsmith_cli"
  ];

  preCheck = ''
    # When test_implicit_retry_for_status_codes calls initialise_api(),
    # and no user strings like LOGNAME or USER is set, getpass will call
    # getpwuid() which will then fail when we enable auto-allocate-uids.
    export USER=nixbld
  '';

  disabledTests = [
    "TestMainCommand"
    # fail in the build sandbox
    "test_yes_skips_the_pre_write_get_entirely"
    "test_declining_writes_and_says_nothing"
    "test_cli_install_docker_has_no_next_steps"
  ];

  meta = {
    homepage = "https://help.cloudsmith.io/docs/cli/";
    description = "Cloudsmith Command Line Interface";
    mainProgram = "cloudsmith";
    changelog = "https://github.com/cloudsmith-io/cloudsmith-cli/blob/v${finalAttrs.version}/CHANGELOG.md";
    maintainers = with lib.maintainers; [
      usertam
      coillteoir
    ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
