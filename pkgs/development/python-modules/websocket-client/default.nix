{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pytestCheckHook,
  python-socks,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "websocket-client";
  version = "1.10.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "websocket-client";
    repo = "websocket-client";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x/FZK91NuxXWhiDAMBJbhbWWi9sJcBIlZGpAqFt0gEY=";
  };

  build-system = [ setuptools ];

  optional-dependencies = {
    optional = [
      python-socks
      # wsaccel is not available at the moment
    ];
  };

  nativeCheckInputs = [
    pytestCheckHook
  ];

  pytestFlags = [
    "websocket/tests"
  ];

  pythonImportsCheck = [ "websocket" ];

  meta = {
    description = "Websocket client for Python";
    homepage = "https://github.com/websocket-client/websocket-client";
    changelog = "https://github.com/websocket-client/websocket-client/blob/${finalAttrs.src.tag}/ChangeLog";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "wsdump";
  };
})
