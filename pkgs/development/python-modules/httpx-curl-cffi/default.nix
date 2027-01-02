{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  curl-cffi,
  httpx,
  typing-extensions,
  uv-dynamic-versioning,
}:

buildPythonPackage (finalAttrs: {
  pname = "httpx-curl-cffi";
  version = "0.1.7";
  pyproject = true;

  src = fetchPypi {
    pname = "httpx_curl_cffi";
    inherit (finalAttrs) version;
    hash = "sha256-h+nnMT7qobfRfRBNkpL5WtF95zFmqbZKUjzs5qdYPA4=";
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [
    curl-cffi
    httpx
    typing-extensions
  ];

  pythonImportsCheck = [
    "httpx_curl_cffi"
  ];

  meta = {
    description = "Httpx transport for curl_cffi (python bindings for curl-impersonate";
    homepage = "https://pypi.org/project/httpx-curl-cffi";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ xanderio ];
  };
})
