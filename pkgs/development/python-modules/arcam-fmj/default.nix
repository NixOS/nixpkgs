{
  lib,
  buildPythonPackage,
  pythonAtLeast,
  fetchFromGitHub,
  hatchling,
  uv-dynamic-versioning,
  aiohttp,
  attrs,
  defusedxml,
  serialx,
  pytest-asyncio,
  pytest-aiohttp,
  pytest-mock,
  pytestCheckHook,
}:

<<<<<<< HEAD
<<<<<<< HEAD
buildPythonPackage rec {
  pname = "arcam-fmj";
  version = "3.1.2";
=======
<<<<<<< HEAD
buildPythonPackage rec {
  pname = "arcam-fmj";
  version = "3.1.2";
=======
buildPythonPackage (finalAttrs: {
  pname = "arcam-fmj";
  version = "3.2.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
buildPythonPackage (finalAttrs: {
  pname = "arcam-fmj";
  version = "3.2.0";
=======
buildPythonPackage rec {
  pname = "arcam-fmj";
  version = "3.1.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "elupus";
    repo = "arcam_fmj";
<<<<<<< HEAD
<<<<<<< HEAD
    tag = version;
    hash = "sha256-W03wTlUa/lf825nbrZjz9ykFWkAxhcW6RI/a/QOkNcw=";
=======
<<<<<<< HEAD
    tag = version;
    hash = "sha256-W03wTlUa/lf825nbrZjz9ykFWkAxhcW6RI/a/QOkNcw=";
=======
    tag = finalAttrs.version;
    hash = "sha256-joEgIGIT9IFbSJCLyJkdS3tMrxETvQDie3/w0ILZdAA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = finalAttrs.version;
    hash = "sha256-joEgIGIT9IFbSJCLyJkdS3tMrxETvQDie3/w0ILZdAA=";
=======
    tag = version;
    hash = "sha256-W03wTlUa/lf825nbrZjz9ykFWkAxhcW6RI/a/QOkNcw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    hatchling
    uv-dynamic-versioning
  ];

  dependencies = [
    aiohttp
    attrs
    defusedxml
    serialx
  ];

  nativeCheckInputs = [
    pytest-asyncio
    pytest-aiohttp
    pytest-mock
    pytestCheckHook
  ];

  pythonImportsCheck = [
    "arcam.fmj"
    "arcam.fmj.client"
    "arcam.fmj.state"
    "arcam.fmj.utils"
  ];

  meta = {
    description = "Python library for speaking to Arcam receivers";
    mainProgram = "arcam-fmj";
    homepage = "https://github.com/elupus/arcam_fmj";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    changelog = "https://github.com/elupus/arcam_fmj/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    changelog = "https://github.com/elupus/arcam_fmj/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    changelog = "https://github.com/elupus/arcam_fmj/releases/tag/${src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
