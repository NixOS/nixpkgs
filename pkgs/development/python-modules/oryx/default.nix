{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  poetry-core,

  # dependencies
  jax,
  jaxlib,
  tensorflow-probability,

  # tests
  inference-gym,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "oryx";
  version = "0.2.9-unstable-2026-10-14";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jax-ml";
    repo = "oryx";
    rev = "3684ad8419aa01c3517c16d12b5df3da8b6dc42a";
    hash = "sha256-yK42sEeuK2jfQqhoFMAGQPNcOAgPlUlvrJW0Bw5FlNI=";
  };

  patches = [
    # JAX 0.12 validates argument names after the while-loop carry is extended.
    ./jax-0.12-while-debug-info.patch
  ];

  build-system = [ poetry-core ];

  dependencies = [
    jax
    jaxlib
    tensorflow-probability
  ];

  pythonImportsCheck = [ "oryx" ];

  nativeCheckInputs = [
    inference-gym
    pytestCheckHook
  ];

  preCheck = ''
    export XLA_FLAGS="--xla_force_host_platform_device_count=2 ''${XLA_FLAGS:-}"
  '';

  disabledTests = [
    # NameError: unbound axis name: foo
    "test_plate_produces_independent_samples"

    # TypeError: _dot_general_shape_rule() missing 1 required keyword-only argument: 'out_sharding'
    "test_can_rewrite_dot_to_einsum"
    "test_can_rewrite_nested_expression_into_single_einsum"

    # ValueError: Variable has already been reaped
    "test_call_list"
    "test_call_tuple"

    # TypeError: unhashable type: 'jaxlib._jax.ArrayImpl'
    "test_function_in_combinator_in_function"

    # AttributeError: 'float' object has no attribute 'shape'
    "test_add_noise_should_add_noise"
    "test_apply_every_should_delay_updates"

    # ValueError: No variable declared for assign: update_1
    "test_optimizer_adam"
    "test_optimizer_noisy_sgd"
    "test_optimizer_rmsprop"
    "test_optimizer_sgd"
    "test_optimizer_sgd_with_momentum"
    "test_optimizer_sgd_with_nesterov_momentum"
  ];

  meta = {
    description = "Library for probabilistic programming and deep learning built on top of Jax";
    homepage = "https://github.com/jax-ml/oryx";
    changelog = "https://github.com/jax-ml/oryx/commits/${finalAttrs.src.rev}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
