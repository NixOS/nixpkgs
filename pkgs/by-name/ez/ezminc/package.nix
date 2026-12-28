{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  perl,
  libminc,
  bicpl,
  itk_5_2,
  fftwFloat,
  gsl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "EZminc";
  version = "2.2.00-unstable-2025-05-06";

  src = fetchFromGitHub {
    owner = "BIC-MNI";
    repo = "EZminc";
    rev = "93b347fa88ab2292a6aa557f77e06b3d3aeb8c98"; # ITK5 branch
    hash = "sha256-oSR5IlAYvBYwnaHRDxnmjkWMXerOITlOPyIgj4nubeU=";
  };

  postPatch = ''
    patchShebangs scripts/*

    # workaround hdf5::h5diff already exists and does not refer to h5diff.
    # Another project has claimed a name in the hdf5::namespace.
    substituteInPlace CMakeLists.txt --replace-fail \
      "set(CMAKE_CXX_STANDARD_REQUIRED ON)" \
      "set(CMAKE_CXX_STANDARD_REQUIRED ON)
       find_package(ITK REQUIRED)"
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    itk_5_2
    libminc
    bicpl
    fftwFloat
    gsl
    perl
  ];

  cmakeFlags = [
    "-DLIBMINC_DIR=${libminc}/lib/cmake"
    "-DEZMINC_BUILD_TOOLS=TRUE"
    "-DEZMINC_BUILD_MRFSEG=TRUE"
    # "-DEZMINC_BUILD_DD=TRUE" # numerous compilation issues
  ];

  doCheck = false; # test programs/data exist but no actual test harness

  meta = {
    homepage = "https://github.com/BIC-MNI/EZminc";
    description = "Collection of Perl and shell scripts for processing MINC files";
    maintainers = with lib.maintainers; [ bcdarwin ];
    platforms = lib.platforms.linux; # can't detect opengl on Darwin
    license = lib.licenses.free;
  };
})
