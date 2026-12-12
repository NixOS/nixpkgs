{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools-scm,
  cython,
  meson-python,
  py-cpuinfo,

  # nativeBuildInputs
  pkg-config,

  # dependencies
  numpy,
  typing-extensions,

  # buildInputs
  c-blosc,
  lz4,
  zstd,

  # optional-dependencies
  crc32c,
  google-crc32c,
  pcodec,
  pyzstd,

  # tests
  msgpack,
  pytestCheckHook,
  pytest-cov-stub,
  importlib-metadata,
}:

buildPythonPackage (finalAttrs: {
  pname = "numcodecs";
  version = "0.17.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "zarr-developers";
    repo = "numcodecs";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-IuZDwXsXDPW48doJutemsyNRgjBI5Cy7U6KKKlX0YXA=";
  };

  build-system = [
    setuptools-scm
    cython
    meson-python
    py-cpuinfo
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  dependencies = [
    numpy
    typing-extensions
  ];

  buildInputs = [
    c-blosc
    lz4
    zstd
  ];
  mesonFlags = [
    (lib.mesonBool "avx2" (stdenv.hostPlatform.isx86 && !stdenv.hostPlatform.avx2Support))
  ]
  ++ map (feat: lib.mesonOption "system_${feat}" "enabled") [
    "blosc"
    "lz4"
    "zstd"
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

  preBuild = ''
    patchShebangs src/numcodecs/_build_utils/
  '';

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
    importlib-metadata
    pyzstd
    zstd
  ]
  ++ lib.concatAttrValues finalAttrs.finalPackage.passthru.optional-dependencies;

  meta = {
    homepage = "https://github.com/zarr-developers/numcodecs";
    changelog = "https://github.com/zarr-developers/numcodecs/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    description = "Buffer compression and transformation codecs for use in data storage and communication applications";
    maintainers = with lib.maintainers; [ doronbehar ];
  };
})
