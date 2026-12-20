{
  lib,
  buildPythonPackage,
  defusedxml,
  fetchFromGitHub,
  hatchling,
  legacy-cgi,
  packaging,
  passlib,
  pip,
  pytestCheckHook,
  pythonAtLeast,
  pythonOlder,
  setuptools,
  twine,
  watchdog,
  webtest,
  build,
  importlib-resources,
}:

buildPythonPackage rec {
  pname = "pypiserver";
  version = "2.4.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pypiserver";
    repo = "pypiserver";
    tag = "v${version}";
    hash = "sha256-uVCFk5He8qadiMVPNrJObaeEIG+rS+h/PGrCBYeM6G8=";
  };

  build-system = [
    hatchling
  ];

  dependencies = [
    defusedxml
    packaging
    pip
  ]
  ++ lib.optionals (pythonAtLeast "3.13") [ legacy-cgi ]
  ++ lib.optionals (pythonOlder "3.12") [ importlib-resources ];

  optional-dependencies = {
    passlib = [ passlib ];
    cache = [ watchdog ];
  };

  nativeCheckInputs = [
    pip
    pytestCheckHook
    setuptools
    twine
    webtest
    build
  ]
  ++ lib.concatAttrValues optional-dependencies;

  __darwinAllowLocalNetworking = true;

  # Tests need these permissions in order to use the FSEvents API on macOS.
  sandboxProfile = ''
    (allow mach-lookup (global-name "com.apple.FSEvents"))
  '';

  preCheck = ''
    export HOME=$TMPDIR
  '';

  disabledTests = [
    # Fails to install the package
    "test_hash_algos"
    "test_pip_install_authed_succeeds"
    "test_pip_install_open_succeeds"
  ];

  disabledTestPaths = [
    # Test requires docker service running
    "docker/test_docker.py"
  ];

  pythonImportsCheck = [ "pypiserver" ];

  meta = {
    description = "Minimal PyPI server for use with pip/easy_install";
    homepage = "https://github.com/pypiserver/pypiserver";
    changelog = "https://github.com/pypiserver/pypiserver/releases/tag/v${version}";
    license = with lib.licenses; [
      mit
      zlib
    ];
    maintainers = with lib.maintainers; [ austinbutler ];
    mainProgram = "pypi-server";
  };
}
