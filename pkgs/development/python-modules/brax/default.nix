{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch,

  # build-system
  hatchling,

  # dependencies
  absl-py,
  etils,
  flask,
  flask-cors,
  flax,
  jax,
  jaxlib,
  jaxopt,
  jinja2,
  ml-collections,
  mujoco,
  mujoco-mjx,
  numpy,
  optax,
  orbax-checkpoint,
  pillow,
  scipy,
  tensorboardx,
  typing-extensions,

  # tests
  dm-env,
  gym,
  pytestCheckHook,
  pytest-xdist,
  transforms3d,
}:

buildPythonPackage (finalAttrs: {
  pname = "brax";
  version = "0.14.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "google";
    repo = "brax";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/oznBa44xKl+9T1YrTVhCbuKZj16V1BTlnmCGRbF45g=";
  };

  patches = [
    # AttributeError: jax.device_put_replicated is deprecated; use jax.device_put instead.
    # See https://docs.jax.dev/en/latest/migrate_pmap.html#drop-in-replacements for a drop-in replacement.
    ./dont-use-device_put_replicated-compat.patch

    # Fix compatibility with mujoco >= 4.1.0, which removed `geom_solmix`
    # Merged upstream (no associated PR), not in a release yet
    # https://github.com/google/brax/commit/0edcab0d58b4551875e78b33d81ecb52b09ef8ef
    (fetchpatch {
      name = "remove-solmix.patch";
      url = "https://github.com/google/brax/commit/0edcab0d58b4551875e78b33d81ecb52b09ef8ef.patch";
      hash = "sha256-KPP93Qf364f6RfLxtfWUHGaR6O43wedP130HIuKLXNQ=";
    })
  ];

  postPatch =
    # TypeError: clip() got an unexpected keyword argument 'a_min'
    ''
      substituteInPlace brax/fluid.py \
        --replace-fail \
          "box = 6.0 * jp.clip(jp.sum(diag_inertia_v, axis=-1), a_min=1e-12)" \
          "box = 6.0 * jp.clip(jp.sum(diag_inertia_v, axis=-1), min=1e-12)"
    ''
    # mujoco >= 3.10 changed mj_fullM's signature from (m, dst, qM) to (m, d, dst).
    + ''
      substituteInPlace brax/generalized/mass_test.py \
        --replace-fail \
          "mujoco.mj_fullM(model, mj_mass_mx, mj_next.qM)" \
          "mujoco.mj_fullM(model, mj_next, mj_mass_mx)"
    '';

  build-system = [
    hatchling
  ];

  dependencies = [
    absl-py
    etils
    flask
    flask-cors
    flax
    jax
    jaxlib
    jaxopt
    jinja2
    ml-collections
    mujoco
    mujoco-mjx
    numpy
    optax
    orbax-checkpoint
    pillow
    scipy
    tensorboardx
    typing-extensions
  ];

  nativeCheckInputs = [
    dm-env
    gym
    pytestCheckHook
    pytest-xdist
    transforms3d
  ];

  disabledTests = [
    # AttributeError: 'functools.partial' object has no attribute 'value'
    "testModelEncoding0"
    "testModelEncoding1"
    "testTrain"
    "testTrainDomainRandomize"

    # ValueError: Error: no decoder found for mesh file 'meshes/pyramid.stl'
    "test_convex_convex"
    "test_dumps"
    "test_dumps_invalidstate_raises"

    # Flaky:
    # AssertionError: Array(-0.00135638, dtype=float32) != 0.0 within 0.001 delta (Array(0.00135638, dtype=float32) difference)
    "test_pendulum_period2"
    # AssertionError: Array(837.4592, dtype=float32) not greater than 990.0
    "testSpeed1"
    # AssertionError: array(0.) != 0.02
    "test_save_and_load_checkpoint"
  ];

  disabledTestPaths = [
    # ValueError: matmul: Input operand 1 has a mismatch in its core dimension
    "brax/generalized/constraint_test.py"
  ];

  pythonImportsCheck = [ "brax" ];

  meta = {
    description = "Massively parallel rigidbody physics simulation on accelerator hardware";
    homepage = "https://github.com/google/brax";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ nim65s ];
  };
})
