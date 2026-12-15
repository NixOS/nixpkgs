{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gettext,
  git,
  swig,

  # build dependencies
  arrow-cpp,
  bzip2,
  curl,
  eigen,
  ffmpeg,
  fox_1_6,
  gdal,
  geos,
  gl2ps,
  gpp,
  gtest,
  jdk,
  libGL,
  libGLU,
  libjpeg,
  libpng,
  libtiff,
  libx11,
  libxcrypt,
  libxcursor,
  libxext,
  libxft,
  libxfixes,
  libxrandr,
  libxrender,
  openscenegraph,
  proj,
  protobuf,
  python3,
  python3Packages,
  xercesc,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sumo";
  version = "1.29.0";

  src = fetchFromGitHub {
    owner = "eclipse-sumo";
    repo = "sumo";
    tag = "v${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-+6jC9DtumjNpjGdauR4CVVKD4SdcAaI3Nc3sNXB5oAM=";
    fetchSubmodules = true;
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    fox_1_6 # for fox-config
    gettext
    git
    python3
    swig
  ];

  buildInputs = [
    arrow-cpp
    bzip2
    curl
    eigen
    ffmpeg
    fox_1_6
    gdal
    geos
    gl2ps
    gpp
    gtest
    jdk
    libGL
    libGLU
    libjpeg
    libpng
    libtiff
    libx11
    libxcrypt
    libxcursor
    libxext
    libxfixes
    libxft
    libxrandr
    libxrender
    openscenegraph
    proj
    protobuf
    python3
    python3Packages.setuptools
    xercesc
    zlib
  ];

  meta = {
    description = "SUMO traffic simulator";
    longDescription = ''
      Eclipse SUMO is an open source, highly
      portable, microscopic and continuous traffic simulation package
      designed to handle large networks. It allows for intermodal
      simulation including pedestrians and comes with a large set of
      tools for scenario creation.
    '';
    homepage = "https://github.com/eclipse/sumo";
    license = lib.licenses.epl20;
    teams = [ lib.teams.geospatial ];
  };
})
