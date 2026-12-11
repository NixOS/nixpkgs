{
  lib,
  aiohttp,
<<<<<<< HEAD
<<<<<<< HEAD
  aresponses,
=======
<<<<<<< HEAD
  aresponses,
=======
  aiointercept,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  aiointercept,
=======
  aresponses,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  awesomeversion,
  buildPythonPackage,
  deepmerge,
  fetchFromGitHub,
  poetry-core,
  pyprojectVersionPatchHook,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  pythonOlder,
  syrupy,
  yarl,
}:

buildPythonPackage (finalAttrs: {
  pname = "aioipp";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.22.0";
=======
<<<<<<< HEAD
  version = "0.22.0";
=======
  version = "0.22.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.22.1";
=======
  version = "0.22.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  disabled = pythonOlder "3.14";

  src = fetchFromGitHub {
    owner = "brianegge";
    repo = "aioipp";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-3Y++bQKioPJC8saiIPZLxCQZwcjRO4bJZwPkuPRbe4c=";
  };

  postPatch = ''
    # https://github.com/brianegge/aioipp/pull/111
    substituteInPlace tests/test_tls_errors.py \
      --replace-fail 'if TYPE_CHECKING:' 'if True:'
  '';

<<<<<<< HEAD
=======
=======
    hash = "sha256-Mq5tf2js67l2tQHvjieY9SIPJiDsL2cD9BDzGEohs9E=";
  };

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Mq5tf2js67l2tQHvjieY9SIPJiDsL2cD9BDzGEohs9E=";
  };

=======
    hash = "sha256-3Y++bQKioPJC8saiIPZLxCQZwcjRO4bJZwPkuPRbe4c=";
  };

  postPatch = ''
    # https://github.com/brianegge/aioipp/pull/111
    substituteInPlace tests/test_tls_errors.py \
      --replace-fail 'if TYPE_CHECKING:' 'if True:'
  '';

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  build-system = [ poetry-core ];

  dependencies = [
    aiohttp
    awesomeversion
    deepmerge
    yarl
  ];

  nativeCheckInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
    aresponses
=======
<<<<<<< HEAD
    aresponses
=======
    aiointercept
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    aiointercept
=======
    aresponses
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    syrupy
  ];

  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "pyipp" ];

  meta = {
    description = "Asynchronous Python client for Internet Printing Protocol (IPP)";
    homepage = "https://github.com/brianegge/aioipp";
    changelog = "https://github.com/brianegge/aioipp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
})
