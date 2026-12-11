{
  lib,
  stdenv,
  aiocontextvars,
  aiohttp,
  aiothreads,
  async-timeout,
  buildPythonPackage,
  colorlog,
  croniter,
  fastapi,
  fetchPypi,
  logging-journald,
  setuptools,
  setuptools-scm,
  pytestCheckHook,
  raven,
  rich,
  setproctitle,
  uvloop,
}:

buildPythonPackage (finalAttrs: {
  pname = "aiomisc";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "18.0.40";
=======
<<<<<<< HEAD
  version = "18.0.40";
=======
  version = "18.0.54";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "18.0.54";
=======
  version = "18.0.40";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-zl8yIP30LuVUoczax9ZaTKm/kH5TmJSYWNwSNkVV47A=";
=======
<<<<<<< HEAD
    hash = "sha256-zl8yIP30LuVUoczax9ZaTKm/kH5TmJSYWNwSNkVV47A=";
=======
    hash = "sha256-B/0HoVOwChXnNFauXp7VIo6UE0aP744EVqwJZUeGkWw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-B/0HoVOwChXnNFauXp7VIo6UE0aP744EVqwJZUeGkWw=";
=======
    hash = "sha256-zl8yIP30LuVUoczax9ZaTKm/kH5TmJSYWNwSNkVV47A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    aiothreads
    colorlog
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ logging-journald ];

  nativeCheckInputs = [
    aiocontextvars
    async-timeout
    fastapi
    pytestCheckHook
    setproctitle
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  optional-dependencies = {
    aiohttp = [ aiohttp ];
    #asgi = [ aiohttp-asgi ];
    cron = [ croniter ];
    #carbon = [ aiocarbon ];
    raven = [
      aiohttp
      raven
    ];
    rich = [ rich ];
    uvloop = [ uvloop ];
  };

  pythonImportsCheck = [ "aiomisc" ];

  # Upstream stopped tagging with 16.2
  doCheck = false;

  # disabledTestPaths = [
  #   # Dependencies are not available at the moment
  #   "tests/test_entrypoint.py"
  #   "tests/test_raven_service.py"
  # ];

  meta = {
    description = "Miscellaneous utils for asyncio";
    homepage = "https://github.com/aiokitchen/aiomisc";
    changelog = "https://github.com/aiokitchen/aiomisc/blob/master/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
