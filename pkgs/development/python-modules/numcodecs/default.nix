{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,
  setuptools-scm,
  cython,
  py-cpuinfo,

  # dependencies
  numpy,
  typing-extensions,

  # optional-dependencies
  crc32c,
  google-crc32c,
  pcodec,
  pyzstd,

  # tests
  msgpack,
  python,
  pytestCheckHook,
  importlib-metadata,
  zstd,
}:

buildPythonPackage (finalAttrs: {
  pname = "numcodecs";
  version = "0.16.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zarr-developers";
    repo = "numcodecs";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-H/sds2Unnk0MSORFPY5ye2ASx4ub0w522BikCxeYbwo=";
  };

  build-system = [
    setuptools
    setuptools-scm
    cython
    py-cpuinfo
  ];

  dependencies = [
    numpy
    typing-extensions
  ];

  passthru = {
    optional-dependencies = {
      crc32c = [ crc32c ];
      google_crc32c = [ google-crc32c ];
      msgpack = [ msgpack ];
      pcodec = [ pcodec ];
      # zfpy = [ zfpy ];
    };
  };

  preBuild = lib.optionalString (stdenv.hostPlatform.isx86 && !stdenv.hostPlatform.avx2Support) ''
    export DISABLE_NUMCODECS_AVX2=1
  '';

  nativeCheckInputs = [
    pytestCheckHook
    importlib-metadata
    pyzstd
    zstd
  ]
  ++ lib.concatAttrValues finalAttrs.finalPackage.passthru.optional-dependencies;

  disabledTestPaths = [
    # https://github.com/zarr-developers/numcodecs/issues/815
    "numcodecs/tests/test_pcodec.py"
  ];

  # https://github.com/NixOS/nixpkgs/issues/255262
  preCheck = "pushd $out/${python.sitePackages}";
  postCheck = "popd";

  meta = {
    homepage = "https://github.com/zarr-developers/numcodecs";
    changelog = "https://github.com/zarr-developers/numcodecs/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    description = "Buffer compression and transformation codecs for use in data storage and communication applications";
    maintainers = with lib.maintainers; [ doronbehar ];
  };
})
