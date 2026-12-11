{
  lib,
  aiohttp,
  aresponses,
  async-timeout,
  buildPythonPackage,
  fetchFromGitHub,
  poetry-core,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "zamg";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.6.0";
=======
<<<<<<< HEAD
  version = "0.6.0";
=======
  version = "0.6.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.6.1";
=======
  version = "0.6.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "killer0071234";
    repo = "python-zamg";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-sGU+fKgEVXtCAFZlTT2Vl1oLVwVJ1t+8s/U6NrnLy20=";
=======
<<<<<<< HEAD
    hash = "sha256-sGU+fKgEVXtCAFZlTT2Vl1oLVwVJ1t+8s/U6NrnLy20=";
=======
    hash = "sha256-C/58AN+d79uu0tIJ15bbSKw5XpNB3fvESOJM9rtTG4c=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-C/58AN+d79uu0tIJ15bbSKw5XpNB3fvESOJM9rtTG4c=";
=======
    hash = "sha256-sGU+fKgEVXtCAFZlTT2Vl1oLVwVJ1t+8s/U6NrnLy20=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pythonRelaxDeps = [ "async-timeout" ];

  build-system = [ poetry-core ];

  dependencies = [
    aiohttp
    async-timeout
  ];

  nativeCheckInputs = [
    aresponses
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
  ];

  pythonImportsCheck = [ "zamg" ];

  disabledTests = [
    # Tests are outdated
    "test_update_fail_3"
    "test_properties_fail_2"
  ];

  meta = {
    description = "Library to read weather data from ZAMG Austria";
    homepage = "https://github.com/killer0071234/python-zamg";
    changelog = "https://github.com/killer0071234/python-zamg/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
}
