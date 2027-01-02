{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  decorator,
  joblib,
  lazy-loader,
  matplotlib,
  msgpack,
  numba,
  numpy,
  pooch,
  scikit-learn,
  scipy,
  soundfile,
  soxr,

  # tests
  pytest-cov-stub,
  pytest-mpl,
  pytestCheckHook,
  resampy,
  samplerate,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "librosa";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "librosa";
    repo = "librosa";
    tag = finalAttrs.version;
    fetchSubmodules = true; # for test data
    hash = "sha256-qfOdVyz06+5ferQc+9gvDLUOQ4tdYKyWHGd9mOjFT6Q=";
  };

  patches = [
    # fix numpy 2.6 deprecation that breaks a test assumption
    ./numpy-2.6-compat.patch
  ];

  build-system = [ setuptools ];

  pythonRelaxDeps = [
    # Only `lazy.attach_stub` is used, which is available in 0.4
    "lazy_loader"
  ];
  dependencies = [
    decorator
    joblib
    lazy-loader
    msgpack
    numba
    numpy
    pooch
    scikit-learn
    scipy
    soundfile
    soxr
  ];

  optional-dependencies.display = [ matplotlib ];

  # check that import works, this allows to capture errors like https://github.com/librosa/librosa/issues/1160
  pythonImportsCheck = [ "librosa" ];

  nativeCheckInputs = [
    pytest-cov-stub
    pytest-mpl
    pytestCheckHook
    resampy
    samplerate
    writableTmpDirAsHomeHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.display;

  disabledTests = [
    # Require internet access
    "test_cite_badversion"
    "test_cite_missing_bib_entry"
    "test_cite_released"
    "test_cite_unreleased"
    "test_core_phase3_return_types"
    "test_example"
    "test_example_info"
    "test_hybrid_tempogram_deprecations"
    "test_interp_variable_grids"
    "test_load_resample"
    "test_loadx"
    "test_stream_file_and_bridge_parity"
    "test_stream_invalid_sources_and_bounds"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # AssertionError (numerical comparison fails)
    "test_beat_track_multi"
    "test_beat_track_multi_bpm_vector"
    "test_melspectrogram_multi"
    "test_melspectrogram_multi_time"
    "test_nnls_matrix"
    "test_nnls_multiblock"
    "test_onset_detect"
    "test_onset_strength_complex_phase_reset"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # Flaky (numerical comparison fails)
    "test_istft_multi"
    "test_pitch_shift_multi"
    "test_time_stretch_multi"
    "test_resample_multichannel"
  ];

  meta = {
    description = "Python library for audio and music analysis";
    homepage = "https://github.com/librosa/librosa";
    changelog = "https://github.com/librosa/librosa/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ carlthome ];
  };
})
