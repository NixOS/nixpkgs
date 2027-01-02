{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  warp-lang,

  # tests
  gitMinimal,
  hypothesis,
  pytestCheckHook,
  torch,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "warp-nn";
  version = "0.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "warp-nn";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3cKLPZx+liVzUMvDIC17rcA7PmW7YOPGbqEfEuHzx1Y=";
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    warp-lang
  ];

  pythonImportsCheck = [ "warp_nn" ];

  nativeCheckInputs = [
    gitMinimal
    hypothesis
    pytestCheckHook
    torch
    writableTmpDirAsHomeHook
  ];

  preCheck = ''
    git init -q
    git add warp_nn
    git -c user.name=tests -c user.email=tests@example.invalid commit -qm baseline
  '';

  disabledTests = [
    # AssertionError: Arrays are not equal
    "test_boundary_gradients"

    # AssertionError: assert False
    # 'AMD Ryzen Threadripper 9970X 32-Cores, 64 logical cores'.startswith('CPU')
    "test_describe_device"

    # AssertionError: Not equal to tolerance rtol=0.005, atol=1e-06
    "test_extreme_values[cpu-float16-none]"
  ];

  disabledTestPaths = lib.optionals stdenv.hostPlatform.isAarch64 [
    # Wrong results on CPUs with SVE (Cortex-A720, Cortex-X925), fine on Neoverse N1
    # AssertionError: [all-close] Failed (at index 0)
    "tests/modules/layers/test_conv_1d.py::test_forward"
    "tests/modules/layers/test_conv_1d.py::test_gradients"
    "tests/modules/layers/test_conv_2d.py::test_forward"
    "tests/modules/layers/test_conv_2d.py::test_gradients"
  ];

  meta = {
    description = "CUDA Graphable Neural Networks for NVIDIA Warp";
    homepage = "https://github.com/NVIDIA/warp-nn";
    changelog = "https://github.com/NVIDIA/warp-nn/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.tost;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
