{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  chardet,
  colored,
  h5py,
  hdf5plugin,
  lxml,
  numpy,
  packaging,
  pygments,
  pytestCheckHook,
  python-dateutil,
  scipy,
  setuptools-scm,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "nexusformat";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.2.0";
=======
<<<<<<< HEAD
  version = "2.2.0";
=======
  version = "2.2.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.2.1";
=======
  version = "2.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    tag = "v${finalAttrs.version}";
    owner = "nexpy";
    repo = "nexusformat";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-xMOpzBVYFFkRk29J/OixbexARL2TZ1QSETpLxRubQCQ=";
=======
<<<<<<< HEAD
    hash = "sha256-xMOpzBVYFFkRk29J/OixbexARL2TZ1QSETpLxRubQCQ=";
=======
    hash = "sha256-BSAtkX0rGWwzMVce0DVDelsgrGOy168rXGsgeij4DbA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-BSAtkX0rGWwzMVce0DVDelsgrGOy168rXGsgeij4DbA=";
=======
    hash = "sha256-xMOpzBVYFFkRk29J/OixbexARL2TZ1QSETpLxRubQCQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
    setuptools-scm
  ];

  dependencies = [
    chardet
    colored
    h5py
    hdf5plugin
    lxml
    numpy
    packaging
    pygments
    python-dateutil
    scipy
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "nexusformat.nexus" ];

  meta = {
    description = "Python API to open, create, and manipulate NeXus data written in the HDF5 format";
    homepage = "https://github.com/nexpy/nexusformat";
    changelog = "https://github.com/nexpy/nexusformat/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ oberth-effect ];
  };
})
