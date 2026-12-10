{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchPypi,
  gql,
  nix-update-script,
  pycryptodome,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "mythic";
  version = "0.2.11";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-Zd+h3R/udLRasktf4b9gSkzFV73dbCuygCTB7ruKP8I=";
  };

  pythonRelaxDeps = [ "gql" ];

  pythonRemoveDeps = [ "asyncio" ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    gql
    pycryptodome
  ];

  # Module has no tests
  doCheck = false;

  pythonImportsCheck = [ "mythic" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Interact with Mythic C2 Framework Instances";
    homepage = "https://pypi.org/project/mythic";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ fab ];
  };
})
