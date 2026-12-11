{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  gitpython,
  numpy,
  onnx,
  onnxscript,
  tensorboard,
  tensordict,
  torch,
  torchvision,

  # optional-dependencies
  wandb,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "rsl-rl-lib";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "6.0.0";
=======
<<<<<<< HEAD
  version = "6.0.0";
=======
  version = "6.1.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "6.1.0";
=======
  version = "6.0.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "leggedrobotics";
    repo = "rsl_rl";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-XTrRus4D6BxQU1KriKQscvRu//JepBH0Q8WqslGYzT8=";
=======
<<<<<<< HEAD
    hash = "sha256-XTrRus4D6BxQU1KriKQscvRu//JepBH0Q8WqslGYzT8=";
=======
    hash = "sha256-R/XcSvzjr2SrL2nzNXmB6LBxXTHz2IheOcqWl1FNeMs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-R/XcSvzjr2SrL2nzNXmB6LBxXTHz2IheOcqWl1FNeMs=";
=======
    hash = "sha256-XTrRus4D6BxQU1KriKQscvRu//JepBH0Q8WqslGYzT8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    gitpython
    numpy
    onnx
    onnxscript
    tensorboard
    tensordict
    torch
    torchvision
  ];

  optional-dependencies = {
    # https://github.com/neptune-ai/neptune-client is archived
    # neptune = [
    #   neptune
    # ];
    wandb = [
      wandb
    ];
  };

  pythonImportsCheck = [ "rsl_rl" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Fast and simple implementation of learning algorithms for robotics";
    homepage = "https://github.com/leggedrobotics/rsl_rl";
    changelog = "https://github.com/leggedrobotics/rsl_rl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ nim65s ];
  };
})
