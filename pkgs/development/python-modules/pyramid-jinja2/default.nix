{
  lib,
  buildPythonPackage,
  fetchPypi,
  webtest,
  markupsafe,
  jinja2,
  pytestCheckHook,
  pytest-cov-stub,
  zope-deprecation,
  pyramid,
  setuptools_80,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyramid-jinja2";
  version = "2.11";
  pyproject = true;

  src = fetchPypi {
    pname = "pyramid_jinja2";
    inherit (finalAttrs) version;
    hash = "sha256-hnire85s4LR8RwR2gKG2AAst5yA4lQt4yMUICGhtfRk=";
  };

  build-system = [ setuptools_80 ];

  dependencies = [
    markupsafe
    jinja2
    pyramid
    zope-deprecation
  ];

  nativeCheckInputs = [
    webtest
    pytestCheckHook
    pytest-cov-stub
  ];

  pythonImportsCheck = [ "pyramid_jinja2" ];

  disabledTests = [
    # AssertionError: Lists differ: ['pyramid_jinja2-2.10',...
    "test_it_relative_to_package"
    # AssertionError: False is not true
    "test_options"
  ];

  meta = {
    description = "Jinja2 template bindings for the Pyramid web framework";
    homepage = "https://github.com/Pylons/pyramid_jinja2";
    license = lib.licenses.bsd0;
    maintainers = [ ];
  };
})
