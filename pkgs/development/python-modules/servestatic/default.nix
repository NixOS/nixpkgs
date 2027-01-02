{
  buildPythonPackage,
  lib,
  fetchFromGitHub,
  hatchling,
  asgiref,
  brotli,
  django,
  httpx,
  pytestCheckHook,
  pytest-timeout,
}:

buildPythonPackage (finalAttrs: {
  pname = "servestatic";
  version = "4.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Archmonger";
    repo = "ServeStatic";
    tag = "${finalAttrs.version}";
    hash = "sha256-iXz9T+h/0XtUJ713lgAJsR+r3BT4Kkms1218uf8YCDg=";
  };

  build-system = [ hatchling ];

  dependencies = [ asgiref ];

  nativeCheckInputs = [
    brotli
    django
    httpx
    pytestCheckHook
    pytest-timeout
  ];

  disabledTests = [
    # does not work when testing at epoch
    "test_modified"
  ];

  meta = {
    description = "Production-grade Python static file server. Middleware or standalone.";
    homepage = "https://github.com/Archmonger/ServeStatic";
    maintainers = with lib.maintainers; [ ma27 ];
    license = lib.licenses.mit;
  };
})
