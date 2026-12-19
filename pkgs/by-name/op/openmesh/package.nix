{
  lib,
  stdenv,
  fetchFromGitLab,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openmesh";
  version = "12.0.0";

  src = fetchFromGitLab {
    domain = "gitlab.vci.rwth-aachen.de:9000";
    owner = "OpenMesh";
    repo = "OpenMesh";
    rev = "OpenMesh-${lib.versions.majorMinor finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-UyXNJpu2mF8E5AqLIcmWGoFD/Isg0KkypohU3MmAlJc=";
  };

  nativeBuildInputs = [ cmake ];

  meta = {
    homepage = "https://www.graphics.rwth-aachen.de/software/openmesh/";
    description = "Generic and efficient polygon mesh data structure";
    maintainers = with lib.maintainers; [ yzx9 ];
    platforms = lib.platforms.all;
    license = lib.licenses.bsd3;
  };
})
