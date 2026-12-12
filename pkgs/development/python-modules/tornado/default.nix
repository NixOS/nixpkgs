{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  pytestCheckHook,

  # for passthru.tests
  distributed,
  jupyter-server,
  jupyterlab,
  matplotlib,
  mitmproxy,
  pytest-tornado,
  pytest-tornasync,
  pyzmq,
  sockjs-tornado,
  urllib3,
}:

buildPythonPackage (finalAttrs: {
  pname = "tornado";
  version = "6.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tornadoweb";
    repo = "tornado";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zLPHjXsOq6ukwbbiN3983mecv+qUQgqZwI+Y5xMZEx4=";
  };

  build-system = [ setuptools ];

  nativeCheckInputs = [ pytestCheckHook ];

  # To allow tests to pass on slower/high-load machines
  env.ASYNC_TEST_TIMEOUT = 30;

  # Since 6.6, tests fail on any unexpected log output. Upstream's test runner
  # (tornado/test/runtests.py) silences the access log; do the same under pytest.
  preCheck = ''
    cat > conftest.py <<'EOF'
    import logging
    logging.getLogger("tornado.access").setLevel(logging.CRITICAL)
    EOF
  '';

  disabledTestPaths = [
    # additional tests that have extra dependencies, run slowly, or produce more output than a simple pass/fail
    # https://github.com/tornadoweb/tornado/blob/v6.2.0/maint/test/README
    "maint/test"
    # Fails under load (timing-sensitive)
    "tornado/test/httputil_test.py::test_disposition_param_linear_performance"
  ];

  pythonImportsCheck = [ "tornado" ];

  __darwinAllowLocalNetworking = true;

  passthru.tests = {
    inherit
      distributed
      jupyter-server
      jupyterlab
      matplotlib
      mitmproxy
      pytest-tornado
      pytest-tornasync
      pyzmq
      sockjs-tornado
      urllib3
      ;
  };

  meta = {
    changelog = "https://www.tornadoweb.org/en/stable/releases/${finalAttrs.src.tag}.html";
    description = "Web framework and asynchronous networking library";
    homepage = "https://www.tornadoweb.org/";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
