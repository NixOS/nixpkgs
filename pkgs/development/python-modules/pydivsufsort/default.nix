{
  buildPythonPackage,
  cmake,
  cython,
  fetchPypi,
  lib,
  numpy,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "pydivsufsort";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.0.20";
=======
<<<<<<< HEAD
  version = "0.0.20";
=======
  version = "0.0.23";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.0.23";
=======
  version = "0.0.20";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  pyproject = true;

  # The repo hosted on github does not have tags, so we use fetchPypi, though
  # we should replace with fetchFromGitHub when we have
  # https://github.com/louisabraham/pydivsufsort/issues/52
  src = fetchPypi {
    inherit (finalAttrs) pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-aFpXkfrl4gDOi3pOXVFbYVP/3nF1MxvQ34GkIRCK1N8=";
=======
<<<<<<< HEAD
    hash = "sha256-aFpXkfrl4gDOi3pOXVFbYVP/3nF1MxvQ34GkIRCK1N8=";
=======
    hash = "sha256-cIf1hgRdj5Bn7ZykSrh8ZthSrTyWdDF9LDs8ac4+pe0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-cIf1hgRdj5Bn7ZykSrh8ZthSrTyWdDF9LDs8ac4+pe0=";
=======
    hash = "sha256-aFpXkfrl4gDOi3pOXVFbYVP/3nF1MxvQ34GkIRCK1N8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    # build.sh picks "the two largest files" out of the cmake output by
    # allocated disk blocks, which depend on the build filesystem, so it can
    # select a soname symlink instead of libdivsufsort. Compare apparent sizes
    # instead.
    ./deterministic-library-selection.patch
  ];

  postPatch = ''
    substituteInPlace setup.py --replace-fail /bin/bash bash
    patchShebangs build.sh
  '';

  nativeBuildInputs = [ cmake ];
  dontUseCmakeConfigure = true;

  build-system = [ setuptools ];
  dependencies = [
    cython
    numpy
  ];

  pythonImportsCheck = [ "pydivsufsort" ];

  meta = {
    description = "Bindings to `libdivsufsort`";
    homepage = "https://github.com/louisabraham/pydivsufsort";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.jmbaur ];
  };
})
