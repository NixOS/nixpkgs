{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  frostwork,
  hatchling,
  hypothesis,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "w3lib";
  version = "2.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scrapy";
    repo = "w3lib";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/U5UOsvfjn56kGK7Ed1xRSLwaGUbHOtjYq2zRXE4ZPA=";
  };

  build-system = [ hatchling ];

  dependencies = [
    frostwork
  ];

  nativeCheckInputs = [
    hypothesis
    pytestCheckHook
  ];

  pythonImportsCheck = [ "w3lib" ];

  meta = {
    description = "Library of web-related functions";
    homepage = "https://github.com/scrapy/w3lib";
    changelog = "https://github.com/scrapy/w3lib/blob/${finalAttrs.src.tag}/NEWS";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
})
