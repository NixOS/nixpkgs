{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  setuptools,
  setuptools-scm,

  # dependencies
  jax,
  msgpack,
  numpy,
  optax,
  orbax-checkpoint,
  pyyaml,
  rich,
  tensorstore,
  treescope,
  typing-extensions,

  # tests
  cloudpickle,
  keras,
  einops,
  flaxlib,
  pytestCheckHook,
  pytest-xdist,
  sphinx,
  tensorflow,
  torch,

  writeScript,
  tomlq,
}:

buildPythonPackage (finalAttrs: {
  pname = "flax";
  version = "0.12.12";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "google";
    repo = "flax";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ERyzGKGu/8Cj5pPwiRatNOACPfwDiwjeqnBWkcnLD4k=";
  };

  patches = [
    # Fix NNX with jax>=0.12.2; merged upstream after v0.12.12:
    # https://github.com/google/flax/pull/5640
    (fetchpatch {
      name = "fix-nnx-jax-0.12.2.patch";
      url = "https://github.com/google/flax/commit/b3243f77ac3bb4a83c490357ff8a6b0444836adb.patch";
      hash = "sha256-PzHmmVmQtVBsd5gqB+3k4GGj6nPoxKSURTqO3QN8fSs=";
    })
  ];

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    flaxlib
    jax
    msgpack
    numpy
    optax
    orbax-checkpoint
    pyyaml
    rich
    tensorstore
    treescope
    typing-extensions
  ];

  pythonImportsCheck = [
    "flax"
    "flax.nnx"
  ];

  nativeCheckInputs = [
    cloudpickle
    einops
    pytestCheckHook
    pytest-xdist
    sphinx
    torch
  ]
  ++ lib.optionals tensorflow.meta.available [
    keras
    tensorflow
  ];

  pytestFlags = [
    # orbax-checkpoint still uses the deprecated jax.sharding.SingleDeviceSharding (jax>=0.12.1)
    "-Wignore:jax.sharding.SingleDeviceSharding is deprecated:DeprecationWarning"
  ];

  disabledTestPaths = [
    # Docs test, needs extra deps + we're not interested in it.
    "docs/_ext/codediff_test.py"

    # The tests in `examples` are not designed to be executed from a single test
    # session and thus either have the modules that conflict with each other or
    # wrong import paths, depending on how they're invoked. Many tests also have
    # dependencies that are not packaged in `nixpkgs` (`clu`, `jgraph`,
    # `tensorflow_datasets`, `vocabulary`) so the benefits of trying to run them
    # would be limited anyway.
    "examples/*"
  ]
  ++ lib.optionals (!tensorflow.meta.available) [
    "tests/io_test.py"
    "tests/tensorboard_test.py"
  ];

  disabledTests = [
    # AssertionError: [Chex] Function 'add' is traced > 1 times!
    "PadShardUnpadTest"

    # AssertionError: nnx_model.kernel.value.sharding = NamedSharding(...
    "test_linen_to_nnx_metadata"

    # AssertionError: 'Linear_0' not found in State({})
    "test_compact_basic"
    # KeyError: 'intermediates'
    "test_linen_submodule"
    "test_pure_nnx_submodule"
    # KeyError: 'counts
    "test_mutable_state"
    # AttributeError: 'Top' object has no attribute '_pytree__state'. Did you mean: '_pytree__flatten'?
    "test_shared_modules"
    # AttributeError: 'MLP' object has no attribute 'scope
    "test_transforms"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # 1-ULP mismatch between eager and jitted init since jax 0.12.1
    # AssertionError: Array([[1.7469548]], dtype=float32) != Array([[1.7469546]], dtype=float32)
    "test_jit_rng_equivalance"
  ];

  passthru = {
    updateScript = writeScript "update.sh" ''
      nix-update flax # does not --build by default
      nix-build . -A flax.src # src is essentially a passthru
      nix-update flaxlib --version="$(${lib.getExe tomlq} <result/Cargo.toml .something.version)" --commit
    '';
  };

  meta = {
    description = "Neural network library for JAX";
    homepage = "https://github.com/google/flax";
    changelog = "https://github.com/google/flax/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ndl ];
  };
})
