{
  lib,
  buildPythonPackage,
  fetchPypi,
  pandas,
  requests,
  zeep,
  hatchling,
}:

buildPythonPackage rec {
  pname = "noaa-coops";
  version = "1.0.1";
  pyproject = true;

  src = fetchPypi {
    pname = "noaa_coops";
    inherit version;
    hash = "sha256-dSMElM28kw+o/h0IsfGfu/OXYFtdpUROyx282uqxzLU=";
  };

  build-system = [ hatchling ];

  dependencies = [
    pandas
    requests
    zeep
  ];

  # The package does not include tests in the PyPI source distribution
  doCheck = false;

  pythonImportsCheck = [
    "noaa_coops"
    "noaa_coops.station"
  ];

  meta = {
    description = "Python wrapper for NOAA CO-OPS Tides & Currents Data and Metadata APIs";
    homepage = "https://github.com/GClunies/noaa_coops";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.jamiemagee ];
  };
}
