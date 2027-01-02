{
  buildPythonPackage,
  fetchFromGitHub,
  lib,
  pythonAtLeast,

  # runtime
  six,

  # tests
  freezegun,
  pytest-mock,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "lomond";
  version = "0.3.4";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "wildfoundry";
    repo = "dataplicity-lomond";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cRdTvYvev67wi77ZPvzOmN1kTPIt3PKwrTPzCX4UFMI=";
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace "'pytest-runner'" ""
  '';

  propagatedBuildInputs = [ six ];

  nativeCheckInputs = [
    freezegun
    pytest-mock
    pytestCheckHook
  ];

  disabledTests = [
    # Makes HTTP requests
    "test_proxy"
    "test_live"
  ]
  ++ lib.optionals (pythonAtLeast "3.12") [
    # https://github.com/wildfoundry/dataplicity-lomond/issues/91
    "test_that_on_ping_responds_with_pong"
  ];

  disabledTestPaths = [
    # requires tornado_4, which is not compatible with python3.10
    "tests/test_integration.py"
  ];

  meta = {
    changelog = "https://github.com/wildfoundry/dataplicity-lomond/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Websocket Client Library";
    homepage = "https://github.com/wildfoundry/dataplicity-lomond";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ jamiemagee ];
  };
})
