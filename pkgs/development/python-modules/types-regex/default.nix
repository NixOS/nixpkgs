{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "types-regex";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2026.11.25.20261127";
=======
<<<<<<< HEAD
  version = "2026.11.25.20261127";
=======
  version = "2026.12.8.20261209";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2026.12.8.20261209";
=======
  version = "2026.11.25.20261127";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    pname = "types_regex";
    inherit (finalAttrs) version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-069kqqsJ4NuWUcjloGaT7is57jySuhiPC/Hqn60ftjY=";
=======
<<<<<<< HEAD
    hash = "sha256-069kqqsJ4NuWUcjloGaT7is57jySuhiPC/Hqn60ftjY=";
=======
    hash = "sha256-vgrnUH3XVrLtXpmIQkPg5qcuWk+Zgrd7SZTcAqMdzlQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-vgrnUH3XVrLtXpmIQkPg5qcuWk+Zgrd7SZTcAqMdzlQ=";
=======
    hash = "sha256-069kqqsJ4NuWUcjloGaT7is57jySuhiPC/Hqn60ftjY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  pythonImportsCheck = [ "regex-stubs" ];

  # Module has no tests
  doCheck = false;

  meta = {
    description = "Typing stubs for regex";
    homepage = "https://github.com/python/typeshed";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ dwoffinden ];
  };
})
