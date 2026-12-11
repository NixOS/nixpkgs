{
  buildPythonPackage,
  faust-cchardet,
  fetchFromGitHub,
  httpx,
  lib,
  pytest-asyncio,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pytouchline-extended";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.4.0";
=======
<<<<<<< HEAD
  version = "1.4.0";
=======
  version = "1.4.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.1";
=======
  version = "1.4.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "brondum";
    repo = "pytouchline";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-SV2g2ZK7HBrnKu4yYHnRIV8dCksMLHwiKweNLvMj7LE=";
=======
<<<<<<< HEAD
    hash = "sha256-SV2g2ZK7HBrnKu4yYHnRIV8dCksMLHwiKweNLvMj7LE=";
=======
    hash = "sha256-lRvP5BmpjWKOnWfnJGaZem7tkVoZWn/LU8Neu6bmykM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lRvP5BmpjWKOnWfnJGaZem7tkVoZWn/LU8Neu6bmykM=";
=======
    hash = "sha256-SV2g2ZK7HBrnKu4yYHnRIV8dCksMLHwiKweNLvMj7LE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail '$GITHUB_REF_NAME' '${finalAttrs.version}'
  '';

  build-system = [ setuptools ];

  dependencies = [
    faust-cchardet
    httpx
  ];

  pythonImportsCheck = [ "pytouchline_extended" ];

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/brondum/pytouchline/releases/tag/${finalAttrs.src.tag}";
    description = "Roth Touchline interface library";
    homepage = "https://github.com/brondum/pytouchline";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
})
