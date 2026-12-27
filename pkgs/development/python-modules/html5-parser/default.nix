{
  lib,
  beautifulsoup4,
  buildPythonPackage,
  chardet,
  fetchFromGitHub,
  lxml,
  pkg-config,
  pkgs,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "html5-parser";
  version = "0.5.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kovidgoyal";
    repo = "html5-parser";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x3IuzQiIJL7dh/YBlmlm4taWnnaBkjC++NoUEvSmK9w=";
  };

  build-system = [ setuptools ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ pkgs.libxml2 ];

  dependencies = [
    chardet
    lxml
  ];

  nativeCheckInputs = [
    beautifulsoup4
    pytestCheckHook
  ];

  pythonImportsCheck = [ "html5_parser" ];

  enabledTestPaths = [ "test/*.py" ];

  meta = {
    description = "Fast C based HTML 5 parsing for python";
    homepage = "https://html5-parser.readthedocs.io";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
