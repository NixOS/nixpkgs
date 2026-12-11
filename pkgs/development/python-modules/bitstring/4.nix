{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  bitarray,
  setuptools,
  hypothesis,
  pytest-benchmark,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "bitstring";
  version = "4.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scott-griffiths";
    repo = "bitstring";
    tag = finalAttrs.version;
    hash = "sha256-6AHmQ8l22qJEcXdSstpehRogSBmAEVlB/Yhr44hGvuc=";
  };

  # tibs is only used by the optional Rust core (BITSTRING_USE_RUST_CORE=1);
  # the default core uses bitarray, and nixpkgs' tibs is too new for 4.x.
  pythonRemoveDeps = [ "tibs" ];

  build-system = [ setuptools ];

  dependencies = [ bitarray ];

  nativeCheckInputs = [
    hypothesis
    pytest-benchmark
    pytestCheckHook
  ];

  pytestFlags = [
    "--benchmark-disable"
  ];

  disabledTestPaths = [
    # require gfloat, which is not packaged
    "tests/test_fp8.py"
    "tests/test_mxfp.py"
  ];

  pythonImportsCheck = [ "bitstring" ];

  # Keep the bulk updater from bumping this to bitstring 5.
  passthru.skipBulkUpdate = true;

  meta = {
    description = "Module for binary data manipulation";
    homepage = "https://github.com/scott-griffiths/bitstring";
    changelog = "https://github.com/scott-griffiths/bitstring/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      prusnak
      seberm
    ];
  };
})
