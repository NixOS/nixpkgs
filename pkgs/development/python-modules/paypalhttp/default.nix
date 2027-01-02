{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch2,

  # build-system
  setuptools,

  # dependencies
  pyopenssl,
  requests,
  six,

  # tests
  pytestCheckHook,
  responses,
}:

buildPythonPackage rec {
  pname = "paypalhttp";
  version = "1.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "paypal";
    repo = "paypalhttp_python";
    tag = version;
    hash = "sha256-3ihcpYtpcejPkiyf4g4jveyNU6flQB2sv9EZ5Pd7tUc=";
  };

  patches = [
    (fetchpatch2 {
      # fix content-type header case sensitiyivy
      url = "https://github.com/paypal/paypalhttp_python/commit/72609783230663b8e34c6f0384837db7b166c8f4.patch";
      hash = "sha256-K2hO3XRrJ+Gm+rLtWRPy0E2syLS4RhNNHIA3w4xVYtY=";
    })
  ];

  build-system = [
    setuptools
  ];

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "1.0.1" "${version}"
    substituteInPlace tests/http_response_test.py \
      --replace-fail assertEquals assertEqual
  '';

  dependencies = [
    requests
    six
    pyopenssl
  ];

  nativeCheckInputs = [
    pytestCheckHook
    responses
  ];

  meta = {
    changelog = "https://github.com/paypal/paypalhttp_python/releases/tag/${version}";
    description = "PayPalHttp is a generic HTTP Client";
    homepage = "https://github.com/paypal/paypalhttp_python";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hexa ];
  };
}
