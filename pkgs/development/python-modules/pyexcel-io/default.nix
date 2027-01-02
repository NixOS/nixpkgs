{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  lml,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyexcel-io";
  version = "0.6.14";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pyexcel";
    repo = "pyexcel-io";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mQPJs6XrPxJZD8WszKWAThjpTOuQbMPnw+DD4MLRDWM=";
  };

  build-system = [ setuptools ];

  dependencies = [ lml ];

  # Tests depend on stuff that depends on this.
  doCheck = false;

  pythonImportsCheck = [ "pyexcel_io" ];

  meta = {
    description = "One interface to read and write the data in various excel formats, import the data into and export the data from databases";
    homepage = "http://docs.pyexcel.org/";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
})
