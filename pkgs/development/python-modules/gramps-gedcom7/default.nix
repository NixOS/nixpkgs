{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  click,
  gedcom7,
  gobject-introspection,
  gramps,
  gtk3,
  pytestCheckHook,
  setuptools-scm,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "gramps-gedcom7";
  version = "0.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "DavidMStraub";
    repo = "gramps-gedcom7";
    tag = "v${finalAttrs.version}";
    hash = "sha256-e4gz7v/pBR3Rxa4pQfmuC4rmt3GG0avnckuS0nrKDcM=";
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    click
    gedcom7
    gramps
  ];

  nativeCheckInputs = [
    gobject-introspection
    pytestCheckHook
  ];

  checkInputs = [ gtk3 ];

  disabledTests = [
    # Wrong MIME type detected for .1 file extension
    "test_media_with_an_unknown_type_is_given_one_and_reported"
  ];

  pythonImportsCheck = [ "gramps_gedcom7" ];

  meta = {
    description = "GEDCOM 7 support for Gramps";
    homepage = "https://github.com/DavidMStraub/gramps-gedcom7";
    changelog = "https://github.com/DavidMStraub/gramps-gedcom7/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ anthonyroussel ];
  };
})
