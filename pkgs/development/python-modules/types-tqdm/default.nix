{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  types-requests,
}:

buildPythonPackage (finalAttrs: {
  pname = "types-tqdm";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.70.0.20261122";
=======
<<<<<<< HEAD
  version = "4.70.0.20261122";
=======
  version = "4.70.0.20261204";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.70.0.20261204";
=======
  version = "4.70.0.20261122";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchPypi {
    pname = "types_tqdm";
    inherit (finalAttrs) version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-8sSsXgQ+5U1zzRq8PxEdx6KrnucX61k7jnMwwybD5ho=";
=======
<<<<<<< HEAD
    hash = "sha256-8sSsXgQ+5U1zzRq8PxEdx6KrnucX61k7jnMwwybD5ho=";
=======
    hash = "sha256-R6NhGTxb+gTBlj40MtPQph/phvQZRfeaUJ2gzglrS44=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-R6NhGTxb+gTBlj40MtPQph/phvQZRfeaUJ2gzglrS44=";
=======
    hash = "sha256-8sSsXgQ+5U1zzRq8PxEdx6KrnucX61k7jnMwwybD5ho=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ setuptools ];

  dependencies = [ types-requests ];

  # This package does not have tests.
  doCheck = false;

  meta = {
    description = "Typing stubs for tqdm";
    homepage = "https://pypi.org/project/types-tqdm/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
