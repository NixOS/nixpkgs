{
  lib,
  stdenv,
  fetchurl,
  cmake,
  pkg-config,
  kdePackages,
  shared-mime-info,
  bison,
  gsl,
  zlib,
  glibcLocales,
  writableTmpDirAsHomeHook,
  which,
  tzdata,

  # Support for importing legacy Origin (.opj) project files
  withLiborigin ? true,
  liborigin,

  # Cantor backend integration for notebook-style computation
  withCantor ? true,
  # FFTW-based Fourier transform support
  withFftw ? true,
  fftw,

  # HDF5 file format import/export
  withHdf5 ? true,
  hdf5,

  # NetCDF file format import/export
  withNetcdf ? true,
  netcdf,

  # Live data support via MQTT
  withMqtt ? true,
  # Live data support via serial port devices
  withQtSerialPort ? true,
  # SVG import/rendering support
  withQtSvg ? true,

  # FITS (Flexible Image Transport System) astronomical data format support
  withFits ? true,
  cfitsio,

  # libcerf special functions (complex error function, etc.) for fitting
  withLibcerf ? true,
  libcerf,

  # MCAP file format support (robotics logging format)
  withMcap ? true,
  zstd,

  # Support for reading CERN ROOT (TH1 histogram) files, which are
  # compressed with zlib or lz4
  withRoot ? true,
  lz4,

  # ReadStat support for reading SPSS/SAS/Stata files; disabled by default on FreeBSD
  withReadstat ? !stdenv.hostPlatform.isFreeBSD,
  readstat,

  # Excel (.xlsx) file format support
  withXlsx ? true,

  # MAT file format (MATLAB) support
  withMatio ? true,
  matio,

  # Discount Markdown rendering support (e.g. for notes)
  withDiscount ? true,
  discount,

  # Orcus library support for importing ODS (OpenDocument Spreadsheet) files
  withOrcus ? true,
  liborcus,
  libixion,
  boost,

  # Eigen3 linear algebra library support
  withEigen ? true,
  eigen,

  # Vector BLF (Binary Logging Format) support for automotive CAN bus data
  withVectorBlf ? true,
  vector-blf,
  dbc-parser-cpp,

  # Apache Arrow / Parquet support
  withParquet ? true,
  arrow-cpp,

  # Python scripting via PySide6
  withPythonScripting ? true,
  python3Packages,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "labplot";
  version = "3.0.0";

  src = fetchurl {
    url = "mirror://kde/stable/labplot/labplot-${finalAttrs.version}.tar.xz";
    hash = "sha256-22T4hEYHqz/JOHNcGy9A4gDkVlERUy1LihCI8mwsB+g=";
  };

  postPatch = ''
    # Prevent bundled 3rdparty/liborigin headers from shadowing system liborigin headers
    # (CMake sorts in-source include paths before external ones, causing an ABI mismatch SIGSEGV)
    substituteInPlace src/CMakeLists.txt \
      --replace-fail \
        ' ''${LIBORIGIN_INCLUDE_DIR} "''${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/liborigin"' \
        ' ''${LIBORIGIN_INCLUDE_DIR}'
    substituteInPlace tests/import_export/Project/CMakeLists.txt \
      --replace-fail \
        ' ''${LIBORIGIN_INCLUDE_DIR} "''${CMAKE_SOURCE_DIR}/src/3rdparty/liborigin"' \
        ' ''${LIBORIGIN_INCLUDE_DIR}'
    # Upstream typo: missing -D prefix causes compiler failure when ENABLE_FITS=OFF
    substituteInPlace CMakeLists.txt \
      --replace-fail 'add_definitions(-FITS_DISABLED)' 'add_definitions(-DFITS_DISABLED)'
    # Upstream bug: ROOTFilterTest is gated only on ZLIB+LZ4, failing when ENABLE_MCAP=ON pulls in LZ4 with ENABLE_ROOT=OFF
    substituteInPlace tests/import_export/CMakeLists.txt \
      --replace-fail \
        'if(ZLIB_FOUND AND LZ4_FOUND AND ENABLE_TEST_IMPORTEXPORT_ROOT)' \
        'if(ENABLE_ROOT AND ZLIB_FOUND AND LZ4_FOUND AND ENABLE_TEST_IMPORTEXPORT_ROOT)'
    # Cantor::cantorlibs references Qt6::Svg in its link interface without calling find_dependency(Qt6Svg)
    substituteInPlace cmake/FindCantor.cmake \
      --replace-fail \
        'if(Cantor_FOUND)' \
        $'if(Cantor_FOUND)\n    find_package(Qt6Svg NO_MODULE REQUIRED)'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    kdePackages.extra-cmake-modules
    shared-mime-info
    bison
    kdePackages.wrapQtAppsHook
  ]
  ++ lib.optionals withPythonScripting [
    python3Packages.shiboken6-generator
    (python3.withPackages (p: [
      p.pyside6
      p.shiboken6
    ]))
  ];

  buildInputs =
    with kdePackages;
    [
      qtbase
      karchive
      kcompletion
      kconfig
      kcoreaddons
      kcrash
      ki18n
      kiconthemes
      kio
      ktextwidgets
      kxmlgui
      kdoctools
      kuserfeedback
      purpose
      syntax-highlighting
      poppler
      ktexteditor
      kwidgetsaddons
    ]
    ++ [
      gsl
      zlib
    ]
    ++ lib.optionals withLiborigin [ liborigin ]
    ++ lib.optionals withCantor [
      kdePackages.cantor
      kdePackages.kparts
      kdePackages.kservice
      kdePackages.qtsvg # referenced by Cantor::cantorlibs link interface
    ]
    ++ lib.optionals withFftw [ fftw ]
    ++ lib.optionals withHdf5 [ hdf5 ]
    ++ lib.optionals withNetcdf [ netcdf ]
    ++ lib.optionals withMqtt [ kdePackages.qtmqtt ]
    ++ lib.optionals withQtSerialPort [ kdePackages.qtserialport ]
    ++ lib.optionals withQtSvg [ kdePackages.qtsvg ]
    ++ lib.optionals withFits [ cfitsio ]
    ++ lib.optionals withLibcerf [ libcerf ]
    ++ lib.optionals withMcap [
      zstd
      lz4
    ]
    ++ lib.optionals withRoot [ lz4 ]
    ++ lib.optionals withReadstat [ readstat ]
    ++ lib.optionals withXlsx [ kdePackages.qxlsx ]
    ++ lib.optionals withMatio [ matio ]
    ++ lib.optionals withDiscount [ discount ]
    ++ lib.optionals withOrcus [
      liborcus
      libixion
      boost # needed for libixion headers
    ]
    ++ lib.optionals withEigen [ eigen ]
    ++ lib.optionals withVectorBlf [
      dbc-parser-cpp
      vector-blf
    ]
    ++ lib.optionals withParquet [ arrow-cpp ]
    ++ lib.optionals withPythonScripting [
      python3
      python3Packages.pyside6
      python3Packages.shiboken6
    ];

  cmakeFlags = [
    (lib.cmakeBool "QT_FIND_PRIVATE_MODULES" true)
    (lib.cmakeBool "ENABLE_REPRODUCIBLE" true)
    (lib.cmakeBool "ENABLE_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "ENABLE_LIBORIGIN" withLiborigin)
    (lib.cmakeBool "ENABLE_CANTOR" withCantor)
    (lib.cmakeBool "ENABLE_FFTW" withFftw)
    (lib.cmakeBool "ENABLE_HDF5" withHdf5)
    (lib.cmakeBool "ENABLE_NETCDF" withNetcdf)
    (lib.cmakeBool "ENABLE_MQTT" withMqtt)
    (lib.cmakeBool "ENABLE_QTSERIALPORT" withQtSerialPort)
    (lib.cmakeBool "ENABLE_QTSVG" withQtSvg)
    (lib.cmakeBool "ENABLE_FITS" withFits)
    (lib.cmakeBool "ENABLE_LIBCERF" withLibcerf)
    (lib.cmakeBool "ENABLE_MCAP" withMcap)
    (lib.cmakeBool "ENABLE_ROOT" withRoot)
    (lib.cmakeBool "ENABLE_READSTAT" withReadstat)
    (lib.cmakeBool "ENABLE_XLSX" withXlsx)
    (lib.cmakeBool "ENABLE_MATIO" withMatio)
    (lib.cmakeBool "ENABLE_DISCOUNT" withDiscount)
    (lib.cmakeBool "ENABLE_ORCUS" withOrcus)
    (lib.cmakeBool "ENABLE_EIGEN3" withEigen)
    (lib.cmakeBool "ENABLE_PARQUET" withParquet)
    (lib.cmakeBool "ENABLE_VECTOR_BLF" withVectorBlf)
    (lib.cmakeBool "ENABLE_PYTHON_SCRIPTING" withPythonScripting)
    (lib.cmakeBool "ENABLE_PYTHON_SDK" false)
    (lib.cmakeBool "LOCAL_DBC_PARSER" false)
    (lib.cmakeBool "LOCAL_VECTOR_BLF" false)
  ]
  ++ lib.optionals withPythonScripting [
    (lib.cmakeFeature "PySide6_INCLUDE_DIRS" "${python3Packages.pyside6}/include/PySide6")
    (lib.cmakeFeature "PySide6_TYPESYSTEMS" "${python3Packages.pyside6}/share/PySide6/typesystems")
    (lib.cmakeFeature "Shiboken6_INCLUDE_DIRS" "${python3Packages.shiboken6}/include/shiboken6")
  ];

  qtWrapperArgs = lib.optionals withPythonScripting [
    "--prefix"
    "PYTHONPATH"
    ":"
    (python3Packages.makePythonPath [
      python3Packages.pyside6
      python3Packages.shiboken6
    ])
  ];

  nativeCheckInputs = [
    glibcLocales
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals withQtSerialPort [ which ]
  ++ lib.optionals withParquet [ tzdata ];

  preCheck = ''
    export QT_QPA_PLATFORM=offscreen
    export TZ=UTC
  ''
  + lib.optionalString withParquet ''
    export TZDIR=${tzdata}/share/zoneinfo
  '';

  doCheck = true;

  enableParallelBuilding = true;

  meta = {
    description = "Free, open source and cross-platform data visualization and analysis software accessible to everyone";
    homepage = "https://labplot.kde.org";
    license = with lib.licenses; [
      asl20
      bsd3
      cc-by-30
      cc0
      gpl2Only
      gpl2Plus
      gpl3Only
      gpl3Plus
      lgpl3Plus
      mit
    ];
    teams = [ lib.teams.ngi ];
    mainProgram = "labplot";
    platforms = lib.platforms.unix;
  };
})
