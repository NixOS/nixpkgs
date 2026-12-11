{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage rec {
  pname = "types-mock";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.2.0.20260518";
=======
<<<<<<< HEAD
  version = "5.2.0.20260518";
=======
  version = "5.2.0.20261122";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.2.0.20261122";
=======
  version = "5.2.0.20260518";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    pname = "types_mock";
    inherit version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Sa+cGKrEyqkODh6EN+IWDNiz8SYFPa5kU9ZbOTWQ/Pk=";
=======
<<<<<<< HEAD
    hash = "sha256-Sa+cGKrEyqkODh6EN+IWDNiz8SYFPa5kU9ZbOTWQ/Pk=";
=======
    hash = "sha256-wgpRwUMYFES19BXQZI3od04KsKwhfELcnPTGym8RMz0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-wgpRwUMYFES19BXQZI3od04KsKwhfELcnPTGym8RMz0=";
=======
    hash = "sha256-Sa+cGKrEyqkODh6EN+IWDNiz8SYFPa5kU9ZbOTWQ/Pk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  # Module has no tests
  doCheck = false;

  meta = {
    description = "Type stub package for the mock package";
    homepage = "https://pypi.org/project/types-mock";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
