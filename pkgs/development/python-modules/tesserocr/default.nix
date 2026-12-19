{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  cysignals,
  cython,
  setuptools,

  # native dependencies
  pkg-config,
  leptonica,
  tesseract5,

  # dependencies
  pillow,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "tesserocr";
  version = "2.13.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sirfz";
    repo = "tesserocr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TDvwckPOnM30s0a+mTTcy/0ZZUb1fHpEO+LwwtseV3Q=";
  };

  build-system = [
    cysignals
    cython
    setuptools
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    leptonica
    tesseract5
  ];

  dependencies = [
    cysignals # also needed at runtime
    pillow
  ];

  pythonImportsCheck = [ "tesserocr" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  preCheck = ''
    rm -rf tesserocr
  '';

  disabledTests = [
    # AssertionError: '.bl' != '.tif'
    "test_init_full"
  ];

  meta = {
    description = "Simple, Pillow-friendly, wrapper around the tesseract-ocr API for Optical Character Recognition (OCR)";
    homepage = "https://github.com/sirfz/tesserocr";
    changelog = "https://github.com/sirfz/tesserocr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mtrsk ];
    platforms = lib.platforms.unix;
  };
})
