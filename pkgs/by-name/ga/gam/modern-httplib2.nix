{
  lib,
  buildPythonPackage,
  certifi,
  cryptography,
  fetchFromGitHub,
  google-api-python-client,
  google-auth,
  google-auth-httplib2,
  h2,
  httpcore,
  pyparsing,
  pysocks,
  pytest-timeout,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "modern-httplib2";
  version = "1.32.1-3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "GAM-team";
    repo = "modern-httplib2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zOe7QEQDogoz7Esu2lW+SLyFb4g+VhDyHdZZwznYNe0=";
  };

  build-system = [ setuptools ];

  dependencies = [
    certifi
    h2
    httpcore
    pyparsing
  ];

  optional-dependencies.socks = [ pysocks ];

  nativeCheckInputs = [
    cryptography
    google-api-python-client
    google-auth
    google-auth-httplib2
    pytest-timeout
    pytestCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.socks;

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "modern_httplib2" ];

  meta = {
    description = "Drop-in replacement for httplib2 powered by httpcore and h2";
    homepage = "https://github.com/GAM-team/modern-httplib2";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ thanegill ];
  };
})
