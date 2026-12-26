{
  lib,
  buildPythonPackage,
  fetchPypi,
  nmap,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "python-nmap";
  version = "0.8.3";
  pyproject = true;

  src = fetchPypi {
    pname = "python_nmap";
    inherit (finalAttrs) version;
    hash = "sha256-NRearGQaRpV5hbzbJ+l74ySuQBWO5A/5Spxq9rI1uBM=";
  };

  pythonRelaxBuildSystem = true;

  build-system = [ uv-build ];

  buildInputs = [ nmap ];

  # Tests requires sudo and performs scans
  doCheck = false;

  pythonImportsCheck = [ "python_nmap" ];

  meta = {
    description = "Python library which helps in using nmap";
    longDescription = ''
      python-nmap is a Python library which helps in using nmap port scanner. It
      allows to easily manipulate nmap scan results and will be a perfect tool
      for systems administrators who want to automatize scanning task and reports.
      It also supports nmap script outputs.
    '';
    homepage = "https://xael.org/pages/python-nmap-en.html";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ fab ];
  };
})
