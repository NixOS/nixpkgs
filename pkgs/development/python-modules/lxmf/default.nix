{
  lib,
  buildPythonPackage,
  fetchPypi,
  # rns optionally depends on lxmf but we can't have two versions of rns in a closure
  propagateRns ? false,
  qrcode,
  rns,
  setuptools,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "lxmf";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.1";
=======
<<<<<<< HEAD
  version = "1.3.1";
=======
  version = "1.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.2";
=======
  version = "1.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "lxmf";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-905ygZepWZofaUywV7gvbIlr8g3thhPusbFn3wK7GZ8=";
=======
<<<<<<< HEAD
    hash = "sha256-905ygZepWZofaUywV7gvbIlr8g3thhPusbFn3wK7GZ8=";
=======
    hash = "sha256-1+PCUrm+JLCK+SOZVeu78X4ArEIeGemTr+Iq/yLtM7s=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-1+PCUrm+JLCK+SOZVeu78X4ArEIeGemTr+Iq/yLtM7s=";
=======
    hash = "sha256-905ygZepWZofaUywV7gvbIlr8g3thhPusbFn3wK7GZ8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  buildInputs = lib.optionals (!propagateRns) [
    rns
  ];

  dependencies = [
    qrcode
  ]
  ++ lib.optionals propagateRns [
    rns
  ];

  pythonImportsCheck = [ "LXMF" ];

  nativeCheckInputs = lib.optionals propagateRns [
    versionCheckHook
  ];

  meta = {
    description = "Lightweight Extensible Message Format for Reticulum";
    homepage = "https://github.com/markqvist/lxmf";
    changelog = "https://github.com/markqvist/LXMF/releases/tag/${finalAttrs.version}";
    license = lib.licenses.reticulum;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "lxmd";
  };
})
