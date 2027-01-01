{
  lib,
  buildPythonPackage,
  fetchFromSourcehut,
  cmake,
  cython,
  setuptools,
  alure2,
}:

buildPythonPackage (finalAttrs: {
  pname = "palace";
  version = "0.2.5";
  pyproject = true;

  src = fetchFromSourcehut {
    owner = "~cnx";
    repo = "palace";
    tag = finalAttrs.version;
    hash = "sha256-kt0Wc3XRQrSug6k2gwH1WetUWWz8AmT+Nm+FTXwZFfw=";
  };

  patches = [
    # Upstream is inactive since 2021 and only supports Cython 0.29
    ./cython-3.patch
    # Importing palace crashes when there is no playback or capture device
    ./no-audio-devices.patch
  ];

  # Nix uses Release CMake configuration instead of what is assumed by palace.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail IMPORTED_LOCATION_NOCONFIG IMPORTED_LOCATION_RELEASE \
      --replace-fail "cmake_minimum_required(VERSION 2.6.0)" "cmake_minimum_required(VERSION 3.10)"
  '';

  build-system = [
    cmake
    cython
    setuptools
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [ alure2 ];

  doCheck = false; # FIXME: tests need an audio device

  pythonImportsCheck = [ "palace" ];

  meta = {
    description = "Pythonic Audio Library and Codecs Environment";
    homepage = "https://mcsinyx.gitlab.io/palace";
    license = lib.licenses.lgpl3Plus;
    maintainers = [ lib.maintainers.McSinyx ];
  };
})
