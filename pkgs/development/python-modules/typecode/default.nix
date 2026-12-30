{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  setuptools,
  setuptools-scm,
  attrs,
  pdfminer-six,
  commoncode,
  plugincode,
  typecode-libmagic,
  pytestCheckHook,
  pytest-xdist,
}:

buildPythonPackage (finalAttrs: {
  pname = "typecode";
  version = "31.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "aboutcode-org";
    repo = "typecode";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SMlHNBRnqKfQLv62EsyJ9P9ZexAp/Drexz+iCecXtvA=";
  };

  dontConfigure = true;

  pythonRelaxDeps = [
    "pluggy"
  ];

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    attrs
    pdfminer-six
    commoncode
    plugincode
    typecode-libmagic
  ];

  nativeCheckInputs = [
    pytestCheckHook
    pytest-xdist
  ];

  disabledTests = [
    "TestFileTypesDataDriven"

    # Many of the failures below are reported in:
    # https://github.com/aboutcode-org/typecode/issues/36

    # fails due to change in file (libmagic) 5.45
    "test_media_image_img"
    # fails due to change in file (libmagic) 5.48
    "test_archive_squashfs_lzo"
    "test_archive_squashfs_xz"
  ];

  pythonImportsCheck = [ "typecode" ];

  meta = {
    description = "Comprehensive filetype and mimetype detection using libmagic and Pygments";
    homepage = "https://github.com/aboutcode-org/typecode";
    changelog = "https://github.com/aboutcode-org/typecode/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
