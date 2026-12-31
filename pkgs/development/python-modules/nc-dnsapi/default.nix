{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  requests,
}:

buildPythonPackage rec {
  pname = "nc-dnsapi";
  version = "1.0.0";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "nbuchwitz";
    repo = "nc_dnsapi";
    rev = "v${version}";
    hash = "sha256-j2B9zYXUtIhAhIX+Y6TLE3EQftQ5M8VJdh93iXkmm64=";
  };

  propagatedBuildInputs = [ requests ];

  pythonImportsCheck = [ "nc_dnsapi" ];

  # no tests
  doCheck = false;

  meta = {
    description = "API wrapper for the netcup DNS api";
    homepage = "https://github.com/nbuchwitz/nc_dnsapi";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [
      veehaitch
      trundle
    ];
  };
}
