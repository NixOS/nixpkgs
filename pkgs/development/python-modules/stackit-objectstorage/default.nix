{
  lib,
  buildPythonPackage,
  fetchPypi,
  hatchling,
  nix-update-script,
  pydantic,
  python-dateutil,
  requests,
  stackit-core,
}:

buildPythonPackage (finalAttrs: {
  pname = "stackit-objectstorage";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.9.0";
=======
<<<<<<< HEAD
  version = "1.9.0";
=======
  version = "1.10.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.10.0";
=======
  version = "1.9.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    pname = "stackit_objectstorage";
    inherit (finalAttrs) version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-4nKH1s6GmO1GD1d5M2jUG5tBhrZW6Bjr++L5Sr2y6O8=";
=======
<<<<<<< HEAD
    hash = "sha256-4nKH1s6GmO1GD1d5M2jUG5tBhrZW6Bjr++L5Sr2y6O8=";
=======
    hash = "sha256-nGzoVxbp5CA5XGPqMfcIS8WcPDZoy+vv7wDYF9h5Gmg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-nGzoVxbp5CA5XGPqMfcIS8WcPDZoy+vv7wDYF9h5Gmg=";
=======
    hash = "sha256-4nKH1s6GmO1GD1d5M2jUG5tBhrZW6Bjr++L5Sr2y6O8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ hatchling ];

  dependencies = [
    pydantic
    python-dateutil
    requests
    stackit-core
  ];

  pythonImportsCheck = [ "stackit.objectstorage" ];

  # Module has no tests
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "STACKIT Object Storage API client for Python";
    homepage = "https://github.com/stackitcloud/stackit-sdk-python";
    changelog = "https://github.com/stackitcloud/stackit-sdk-python/blob/services/objectstorage/v${finalAttrs.version}/services/objectstorage/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})
