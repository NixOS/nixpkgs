{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  async-upnp-client,
  zeroconf,
  pytestCheckHook,
  pytest-asyncio,
}:

buildPythonPackage (finalAttrs: {
  pname = "wiim";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.4.1";
=======
<<<<<<< HEAD
  version = "0.4.1";
=======
  version = "0.4.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.4.2";
=======
  version = "0.4.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Linkplay2020";
    repo = "wiim";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-hVSDYT9hjXRvB6lbCKCcj2mNS8szHgRichiq/2n5Uwc=";
=======
<<<<<<< HEAD
    hash = "sha256-hVSDYT9hjXRvB6lbCKCcj2mNS8szHgRichiq/2n5Uwc=";
=======
    hash = "sha256-K8Ht9PH6YbvsDUnwQCWcUgtQfl7MuQi6PJospoXtwxI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-K8Ht9PH6YbvsDUnwQCWcUgtQfl7MuQi6PJospoXtwxI=";
=======
    hash = "sha256-hVSDYT9hjXRvB6lbCKCcj2mNS8szHgRichiq/2n5Uwc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    async-upnp-client
    zeroconf
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-asyncio
  ];

  disabledTests = [
    # ValueError: Device u is not managed by the controller
    "test_async_join_group"
  ];

  pythonImportsCheck = [ "wiim" ];

  meta = {
    description = "Python-based API interface for controlling and communicating with WiiM audio devices";
    homepage = "https://github.com/Linkplay2020/wiim";
    changelog = "https://github.com/Linkplay2020/wiim/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ jamiemagee ];
  };
})
