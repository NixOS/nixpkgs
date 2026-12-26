{
  lib,
  brotli,
  buildPythonPackage,
  camelot,
  defusedxml,
  fetchFromGitHub,
  fonttools,
  lxml,
  pillow,
  pytest-cov-stub,
  pytestCheckHook,
  qrcode,
  setuptools,
  uharfbuzz,
}:

buildPythonPackage rec {
  pname = "fpdf2";
  version = "2.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "py-pdf";
    repo = "fpdf2";
    tag = version;
    hash = "sha256-/B+1NnNbahQe0Yc5wr7SzwUsugJRnTPc0JcMtY7OsKw=";
  };

  build-system = [ setuptools ];

  dependencies = [
    defusedxml
    fonttools
    pillow
  ];

  nativeCheckInputs = [
    brotli
    camelot
    lxml
    pytest-cov-stub
    pytestCheckHook
    qrcode
    uharfbuzz
  ];

  disabledTestPaths = [
    "test/table/test_table_extraction.py" # tabula-py not packaged yet
    "test/signing/test_sign.py" # endesive not packaged yet
  ];

  disabledTests = [
    "test_png_url" # tries to download file
    "test_flextemplate_elements" # hash mismatch
    "test_flextemplate_keep_aspect_ratio" # hash mismatch
    "test_flextemplate_rotation" # hash mismatch
    "test_page_background" # tries to download file
    "test_table_with_qrcode" # hash mismatch
    "test_template_qrcode" # hash mismatch
    "test_twitter_emoji_shaping" # hash mismatch
    "test_twitter_emoji_text" # hash mismatch
  ];

  meta = {
    homepage = "https://github.com/py-pdf/fpdf2";
    description = "Simple PDF generation for Python";
    changelog = "https://github.com/py-pdf/fpdf2/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [ jfvillablanca ];
  };
}
