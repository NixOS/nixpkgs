{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aiohttp,
  python-dateutil,
  typing-extensions,
}:

buildPythonPackage rec {
  pname = "twitchapi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.6.0";
=======
<<<<<<< HEAD
  version = "4.6.0";
=======
  version = "4.6.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.6.1";
=======
  version = "4.6.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Teekeks";
    repo = "pyTwitchAPI";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-eEy78zVctQsC+hFyrBQEmVfK02bf24IyuibUVSWJWU0=";
=======
<<<<<<< HEAD
    hash = "sha256-eEy78zVctQsC+hFyrBQEmVfK02bf24IyuibUVSWJWU0=";
=======
    hash = "sha256-LXNfw309hKjLDgp6i7B58t/m5voYQ4pDMMLwWsIxYeQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-LXNfw309hKjLDgp6i7B58t/m5voYQ4pDMMLwWsIxYeQ=";
=======
    hash = "sha256-eEy78zVctQsC+hFyrBQEmVfK02bf24IyuibUVSWJWU0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    sed -i "/document_enum/d" twitchAPI/type.py
  '';

  pythonRemoveDeps = [
    "enum-tools"
  ];

  build-system = [ setuptools ];

  dependencies = [
    aiohttp
    python-dateutil
    typing-extensions
  ];

  # upstream has no tests
  doCheck = false;

  pythonImportsCheck = [
    "twitchAPI.chat"
    "twitchAPI.eventsub"
    "twitchAPI.helper"
    "twitchAPI.oauth"
    "twitchAPI.twitch"
    "twitchAPI.type"
  ];

  meta = {
    changelog = "https://github.com/Teekeks/pyTwitchAPI/blob/${src.tag}/docs/changelog.rst";
    description = "Python implementation of the Twitch Helix API, EventSub and Chat";
    homepage = "https://github.com/Teekeks/pyTwitchAPI";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dotlambda
    ];
  };
}
