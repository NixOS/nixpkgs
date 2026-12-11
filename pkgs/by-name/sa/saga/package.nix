{
  lib,
  stdenv,
  config,
  fetchurl,

  # nativeBuildInputs
  cmake,
  dos2unix,
  pkg-config,
  wrapGAppsHook3,
  # cuda-specific
  cudaPackages,
  # darwin-specific
  desktopToDarwinBundle,

  # buildInputs
  curl,
  fftw,
  gdal,
  giflib,
  hdf5,
  libharu,
  libiodbc,
  libpq,
  libsForQt5,
  libsvm,
  opencv,
  pdal,
  proj,
  qhull,
  vigra,
  wxwidgets_3_2,
  xz,
  # darwin-specific
  netcdf,
  poppler,
  sqlite,
  unixodbc,

  cudaSupport ? config.cudaSupport,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "saga";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "9.14.3";

  src = fetchurl {
    url = "mirror://sourceforge/saga-gis/saga-${finalAttrs.version}.tar.gz";
    hash = "sha256-4skrHG9sKLdDJLqhKbXCy90zv3Khr/VTuyLM+YkEs/8=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "9.14.4";

  src = fetchurl {
    url = "mirror://sourceforge/saga-gis/saga-${finalAttrs.version}.tar.gz";
    hash = "sha256-Jmnt5ctlbmvYHV/GiC5Pyy00L0hGMu2VBgj/YlN2FPs=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "9.14.3";

  src = fetchurl {
    url = "mirror://sourceforge/saga-gis/saga-${finalAttrs.version}.tar.gz";
    hash = "sha256-4skrHG9sKLdDJLqhKbXCy90zv3Khr/VTuyLM+YkEs/8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "saga-${finalAttrs.version}/saga-gis";

  postPatch = ''
    dos2unix src/saga_core/saga_gui/res/org.saga_gis.saga_gui.desktop
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    dos2unix
    pkg-config
    wrapGAppsHook3
  ]
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_nvcc
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
  ];

  buildInputs = [
    curl
    fftw
    gdal
    giflib
    hdf5
    libharu
    libiodbc
    libpq
    libsForQt5.dxflib
    libsvm
    opencv
    pdal
    proj
    qhull
    vigra
    wxwidgets_3_2
    xz
  ]
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_cudart
  ]
  # See https://groups.google.com/forum/#!topic/nix-devel/h_vSzEJAPXs
  # for why the have additional buildInputs on darwin
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    netcdf
    poppler
    sqlite
    unixodbc
  ];

  cmakeFlags = [
    (lib.cmakeBool "OpenMP_SUPPORT" (!stdenv.hostPlatform.isDarwin))
    (lib.cmakeFeature "wxWidgets_CONFIG_EXECUTABLE" "${lib.getExe' (lib.getDev wxwidgets_3_2) "wx-config"}")
  ];

  meta = {
    description = "System for Automated Geoscientific Analyses";
    homepage = "https://saga-gis.sourceforge.io";
    changelog = "https://sourceforge.net/p/saga-gis/wiki/Changelog%20${finalAttrs.version}/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      mpickering
    ];
    teams = [ lib.teams.geospatial ];
    platforms = with lib.platforms; unix;
  };
})
