{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  parsel,
  jmespath,
  itemadapter,
  pytestCheckHook,
}:

buildPythonPackage rec {
  pname = "itemloaders";
  version = "1.5.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "scrapy";
    repo = "itemloaders";
    tag = "v${version}";
    hash = "sha256-RUpz6TPHNknJ5UPSnxC+tUC00y8hFrvzeU7s2ojf2WM=";
  };

  build-system = [ hatchling ];

  dependencies = [
    parsel
    jmespath
    itemadapter
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "itemloaders" ];

  meta = {
    description = "Library to populate items using XPath and CSS with a convenient API";
    homepage = "https://github.com/scrapy/itemloaders";
    changelog = "https://github.com/scrapy/itemloaders/raw/v${version}/docs/release-notes.rst";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
