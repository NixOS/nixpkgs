{
  buildPythonPackage,
  remctl,
  setuptools,
}:

buildPythonPackage {
  pname = "pyremctl";
  pyproject = true;
  inherit (remctl) version src;

  sourceRoot = "${remctl.src.name}/python";

  build-system = [ setuptools ];

  buildInputs = [ remctl ];

  pythonImportsCheck = [ "remctl" ];

  doCheck = false; # requires Kerberos KDC running

  meta = {
    inherit (remctl.meta) license maintainers;
    description = "Python bindings for remctl remote command execution";
    homepage = "https://github.com/rra/remctl/blob/${remctl.src.rev}/python/README";
  };
}
