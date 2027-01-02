{
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  lib,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "formerly";
  version = "0.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scrapy";
    repo = "formerly";
    tag = finalAttrs.version;
    hash = "sha256-RjL9I0noNRfSSt52tTQoBRaPg4VyHmxlkjRIYZseXHU=";
  };

  build-system = [ hatchling ];

  pythonImportsCheck = [ "formerly" ];

  nativeCheckInputs = [
    pytestCheckHook
  ];

  meta = {
    changelog = "https://github.com/scrapy/formerly/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    description = "Deprecate a class that users inherit from";
    homepage = "https://github.com/scrapy/formerly";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
})
