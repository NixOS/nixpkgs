{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # propagates
  paypalhttp,

  # tersts
  pytestCheckHook,
  responses,
}:

buildPythonPackage rec {
  pname = "paypal-checkout-serversdk";
  version = "1.0.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "paypal";
    repo = "Checkout-Python-SDK";
    tag = version;
    hash = "sha256-04ojNJeqVMdhnGpeCD+wzgKGLI22tVvrMW3gF/SH7KU=";
  };

  postPatch = ''
    # outdated python2 samples
    rm -rf sample

    substituteInPlace setup.py \
      --replace-fail "1.0.0" "${version}"
  '';

  build-system = [ setuptools ];

  dependencies = [ paypalhttp ];

  nativeCheckInputs = [
    pytestCheckHook
    responses
  ];

  disabledTests = [
    # network tests
    "testOrdersPatchTest"
    "testOrdersCreateTest"
    "testOrderGetRequestTest"
  ];

  meta = {
    description = "Python SDK for Checkout RESTful APIs";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ hexa ];
  };
}
