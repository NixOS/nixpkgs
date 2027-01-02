{
  lib,
  buildPythonPackage,
  fetchPypi,
  cmake,
  ninja,
  scikit-build-core,
  sabnzbd,
}:

buildPythonPackage rec {
  pname = "sabctools";
  version = "10.5.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-9j0+kY8Quz+4A+e4naw+Srh+KNbVGid4hrCov8M/msE=";
  };

  build-system = [
    cmake
    ninja
    scikit-build-core
  ];

  dontUseCmakeConfigure = true;

  pythonImportsCheck = [ "sabctools" ];

  passthru = {
    # SABnzbd's updater pins sabctools to the version required for downloads.
    # nixpkgs-update: no auto update
    updateScript = null;
    tests = { inherit sabnzbd; };
  };

  meta = {
    description = "C implementations of functions for use within SABnzbd";
    homepage = "https://github.com/sabnzbd/sabctools";
    changelog = "https://github.com/sabnzbd/sabctools/releases/tag/v${version}";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
  };
}
