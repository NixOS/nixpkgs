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
  version = "10.6.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-1ZgFrSYhWM4Yd5GlyqoEGYekLWAPk+c9uMvkFUu36Ig=";
  };

  build-system = [
    cmake
    ninja
    scikit-build-core
  ];

  dontUseCmakeConfigure = true;

  pythonImportsCheck = [ "sabctools" ];

  passthru.tests = {
    inherit sabnzbd;
  };

  meta = {
    description = "C implementations of functions for use within SABnzbd";
    homepage = "https://github.com/sabnzbd/sabctools";
    changelog = "https://github.com/sabnzbd/sabctools/releases/tag/v${version}";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
  };
}
