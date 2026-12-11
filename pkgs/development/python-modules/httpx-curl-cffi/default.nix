{
  lib,
  buildPythonPackage,
  fetchPypi,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pdm-backend,
  curl-cffi,
  httpx,
  typing-extensions,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  hatchling,
  curl-cffi,
  httpx,
  typing-extensions,
  uv-dynamic-versioning,
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  pdm-backend,
  curl-cffi,
  httpx,
  typing-extensions,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

buildPythonPackage (finalAttrs: {
  pname = "httpx-curl-cffi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.1.5";
=======
<<<<<<< HEAD
  version = "0.1.5";
=======
  version = "0.1.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.1.7";
=======
  version = "0.1.5";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    pname = "httpx_curl_cffi";
    inherit (finalAttrs) version;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-F37plo6doUJAcBeBbMP7CKsoGxNPdzqTWbakZQpsgfM=";
  };

  build-system = [
    pdm-backend
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-h+nnMT7qobfRfRBNkpL5WtF95zFmqbZKUjzs5qdYPA4=";
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-F37plo6doUJAcBeBbMP7CKsoGxNPdzqTWbakZQpsgfM=";
  };

  build-system = [
    pdm-backend
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
