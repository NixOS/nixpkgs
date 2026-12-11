{
  lib,
  aiohttp,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage rec {
  pname = "asyncsleepiq";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.9.1";
=======
<<<<<<< HEAD
  version = "1.9.1";
=======
  version = "1.9.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.9.2";
=======
  version = "1.9.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-qVhfM9GVDx1tX5yHtJOmygnin3BrWtexrmP5dBFhIj8=";
=======
<<<<<<< HEAD
    hash = "sha256-qVhfM9GVDx1tX5yHtJOmygnin3BrWtexrmP5dBFhIj8=";
=======
    hash = "sha256-rVe9DaJRddmcOVjhCdq0ugPerDiroxDyveCXB5lLnww=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-rVe9DaJRddmcOVjhCdq0ugPerDiroxDyveCXB5lLnww=";
=======
    hash = "sha256-qVhfM9GVDx1tX5yHtJOmygnin3BrWtexrmP5dBFhIj8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ setuptools ];

  propagatedBuildInputs = [ aiohttp ];

  # upstream has no tests
  doCheck = false;

  pythonImportsCheck = [ "asyncsleepiq" ];

  meta = {
    description = "Async interface to SleepIQ API";
    homepage = "https://github.com/kbickar/asyncsleepiq";
    changelog = "https://github.com/kbickar/asyncsleepiq/releases/tag/v${version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dotlambda ];
  };
}
