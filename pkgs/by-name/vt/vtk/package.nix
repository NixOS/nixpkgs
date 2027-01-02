{
  lib,
  newScope,
  stdenv,
  fetchurl,
  cmake,
  ninja,
  pkg-config,

  # common dependencies
  tk,
  mpi,
  python3Packages,
  conduit,
  catalyst,
  cli11,
  boost,
  eigen,
  verdict,

  # common data libraries
  lz4,
  xz,
  zlib,
  pugixml,
  expat,
  jsoncpp,
  libxml2,
  exprtk,
  utf8cpp,
  libarchive,
  nlohmann_json,

  # filters
  openturns,
  openslide,
  onnxruntime,

  # io modules
  cgns,
  adios2,
  liblas,
  gdal,
  pdal,
  alembic,
  imath,
  openvdb,
  c-blosc,
  unixodbc,
  libpq,
  libmysqlclient,
  ffmpeg,
  libjpeg,
  libpng,
  libtiff,
  proj,
  sqlite,
  libogg,
  libharu,
  libtheora,
  hdf5,
  netcdf,
  opencascade-occt,
  openusd,

  # threading
  onetbb,
  llvmPackages,

  # rendering
  viskores,
  freetype,
  fontconfig,
  libx11,
  libxfixes,
  libxrender,
  libxcursor,
  gl2ps,
  libGL,
  qt6,

  # custom options
  withQt6 ? false,
  # To avoid conflicts between the propagated vtkPackages.hdf5
  # and the input hdf5 used by most downstream packages,
  # we set mpiSupport to false by default.
  mpiSupport ? false,
  pythonSupport ? false,

  # passthru.tests
  testers,
}:
let
  vtkPackages = lib.makeScope newScope (self: {
    inherit
      mpi
      mpiSupport
      python3Packages
      pythonSupport
      ;

    hdf5 = hdf5.override {
      inherit mpi mpiSupport;
      cppSupport = !mpiSupport;
    };
    netcdf = self.callPackage netcdf.override { };
    conduit = self.callPackage conduit.override { };
    catalyst = self.callPackage catalyst.override { };
    adios2 = self.callPackage adios2.override { };
    cgns = self.callPackage cgns.override { };
    viskores = self.callPackage viskores.override { };
    gdal = self.callPackage gdal.override { useMinimalFeatures = true; };
    pdal = self.callPackage pdal.override { };
    # vtk fail to configure with openusd with materialX support
    # see https://github.com/AcademySoftwareFoundation/MaterialX/pull/2752
    openusd = openusd.override { withMaterialX = false; };
  });
  vtkBool = feature: bool: lib.cmakeFeature feature "${if bool then "YES" else "NO"}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "vtk";
  version = "9.7.3";

  src = fetchurl {
    url = "https://www.vtk.org/files/release/${lib.versions.majorMinor finalAttrs.version}/VTK-${finalAttrs.version}.tar.gz";
    hash = "sha256-IHcVagRkOCs26IzxBeisghF6xl6n3DF8BecEgKKN8n0=";
  };

  patches = [
    ./openvdb-12.patch
  ];

  # 1. The vendored pegtl module creates a `pegtl` CMake target, which clashes with the `pegtl` target
  #    exported by openusd >= 26.05 when VTK::IOUSD calls find_package(pxr).
  #    Rename the module VTK::pegtl -> VTK::vtkpegtl so that its target becomes `vtkpegtl`.
  # 2. Remove VTK's outdated FindHDF5.cmake patch which does not recognize HDF5_PROVIDES_PARALLEL
  #    introduced in HDF5 >= 2.0, so CMake's own FindHDF5.cmake is used instead.
  postPatch = ''
    substituteInPlace \
      ThirdParty/pegtl/vtk.module \
      ThirdParty/pegtl/vtkpegtl/CMakeLists.txt \
      Common/DataModel/vtk.module \
      IO/MotionFX/vtk.module \
      --replace-fail \
        "VTK::pegtl" \
        "VTK::vtkpegtl"

    rm CMake/patches/99/FindHDF5.cmake
    substituteInPlace CMake/vtkInstallCMakePackage.cmake \
      --replace-fail "  patches/99/FindHDF5.cmake" ""

    # HDF5 >= 2.x propagates -D_GNU_SOURCE to its consumers, which exposes glibc's
    # comparison_fn_t and clashes with the private typedef of the same name in h5hut.
    substituteInPlace \
      ThirdParty/h5hut/vtkh5hut/src/h5core/private/h5t_io.h \
      ThirdParty/h5hut/vtkh5hut/src/h5core/h5t_io.c \
      ThirdParty/h5hut/vtkh5hut/src/h5core/h5t_octree.c \
      ThirdParty/h5hut/vtkh5hut/src/h5core/h5t_store.c \
      --replace-fail "comparison_fn_t" "h5t_comparison_fn_t"
  '';

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config # required for finding MySQL
  ]
  ++ lib.optionals pythonSupport [
    python3Packages.python
    python3Packages.pythonRecompileBytecodeHook
  ]
  ++ lib.optional (
    pythonSupport && stdenv.buildPlatform == stdenv.hostPlatform
  ) python3Packages.pythonImportsCheckHook;

  buildInputs = [
    liblas
    alembic
    imath
    c-blosc
    unixodbc
    libpq
    libmysqlclient
    ffmpeg
    opencascade-occt
    fontconfig
    openturns
    libarchive
    libGL
    openvdb
    onnxruntime
    vtkPackages.gdal
    vtkPackages.pdal
    vtkPackages.openusd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libxfixes
    libxrender
  ]
  ++ lib.optional mpiSupport mpi
  ++ lib.optional pythonSupport tk;

  # propagated by vtk-config.cmake
  propagatedBuildInputs = [
    eigen
    boost
    verdict
    freetype
    lz4
    xz
    zlib
    expat
    exprtk
    pugixml
    jsoncpp
    libxml2
    utf8cpp
    nlohmann_json
    libjpeg
    libpng
    libtiff
    proj
    sqlite
    libogg
    libharu
    libtheora
    cli11
    openslide
    onetbb
    vtkPackages.hdf5
    vtkPackages.cgns
    vtkPackages.adios2
    vtkPackages.netcdf
    vtkPackages.conduit
    vtkPackages.catalyst
    vtkPackages.viskores
  ]
  ++ lib.optionals stdenv.cc.isClang [
    llvmPackages.openmp
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
    libxcursor
    gl2ps
  ]
  ++ lib.optionals withQt6 [ qt6.qttools ]
  # create meta package providing dist-info for python3Packages.vtk that common cmake build does not do
  ++ lib.optionals pythonSupport [
    (python3Packages.mkPythonMetaPackage {
      inherit (finalAttrs) pname version meta;
      dependencies =
        with python3Packages;
        [
          numpy
          matplotlib
        ]
        ++ lib.optional mpiSupport (mpi4py.override { inherit mpi; });
    })
  ];

  cmakeFlags = [
    # During installPhase, keep rpath that came from target_link_libraries() of imported targets.
    # Typically libgeotiff,liblaszip propagated from liblas and libmariadb found by pkg-config.
    (lib.cmakeBool "CMAKE_INSTALL_RPATH_USE_LINK_PATH" true)
    # Required for locating the FindOpenVDB.cmake module
    # TODO: Add a setup hook in openvdb to append CMAKE_MODULE_PATH to cmakeFlagsArray
    (lib.cmakeFeature "CMAKE_MODULE_PATH" "${lib.getDev openvdb}/lib/cmake/OpenVDB")
    (lib.cmakeFeature "OpenVDB_CMAKE_PATH" "${lib.getDev openvdb}/lib/cmake/OpenVDB")
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")

    # vtk common configure options
    (lib.cmakeBool "VTK_DISPATCH_SOA_ARRAYS" true)
    (lib.cmakeBool "VTK_ENABLE_CATALYST" true)
    (lib.cmakeBool "VTK_WRAP_SERIALIZATION" true)
    (lib.cmakeBool "VTK_BUILD_ALL_MODULES" true)
    (lib.cmakeBool "VTK_ENABLE_REMOTE_MODULES" false)
    (lib.cmakeBool "VTK_VERSIONED_INSTALL" false)
    (lib.cmakeBool "VTK_SMP_ENABLE_OPENMP" true)
    (lib.cmakeFeature "VTK_SMP_IMPLEMENTATION_TYPE" "TBB")

    # use system packages if possible
    (lib.cmakeBool "VTK_USE_EXTERNAL" true)
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_fast_float" false) # required version incompatible
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_vtkpegtl" false) # required version incompatible
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_fides" false) # missing in nixpkgs
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_ioss" false) # missing in nixpkgs
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_token" false) # missing in nixpkgs
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_fmt" false) # prefer vendored fmt
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_scn" false) # missing in nixpkgs
    (lib.cmakeBool "VTK_MODULE_USE_EXTERNAL_VTK_gl2ps" stdenv.hostPlatform.isLinux) # external gl2ps causes failure linking to macOS OpenGL.framework

    # IO
    (vtkBool "VTK_MODULE_ENABLE_VTK_IOIFC" false) # ifcopenshell is broken on Darwin and depends on serial hdf5

    # Rendering
    (vtkBool "VTK_MODULE_ENABLE_VTK_RenderingRayTracing" false) # ospray
    (vtkBool "VTK_MODULE_ENABLE_VTK_RenderingOpenXR" false) # openxr
    (vtkBool "VTK_MODULE_ENABLE_VTK_RenderingOpenVR" false) # openvr
    (vtkBool "VTK_MODULE_ENABLE_VTK_RenderingAnari" false) # anari

    # withQt6
    (vtkBool "VTK_GROUP_ENABLE_Qt" withQt6)
    (lib.cmakeFeature "VTK_QT_VERSION" "6")

    # pythonSupport
    (lib.cmakeBool "VTK_USE_TK" pythonSupport)
    (vtkBool "VTK_GROUP_ENABLE_Tk" pythonSupport)
    (lib.cmakeBool "VTK_WRAP_PYTHON" pythonSupport)
    (lib.cmakeBool "VTK_BUILD_PYI_FILES" pythonSupport)

    # mpiSupport
    (lib.cmakeBool "VTK_USE_MPI" mpiSupport)
    (vtkBool "VTK_GROUP_ENABLE_MPI" mpiSupport)
  ];

  pythonImportsCheck = [ "vtk" ];

  # Absolute install path doesn't work for VTK's CMake files, so split it after.
  # Now vtk-prefix.cmake resolves to dev output (other CMake, includes), and the
  # fixups below repoint the library references to absolute paths.
  postInstall = ''
    moveToOutput lib/vtk "$dev"
  '';

  dontWrapQtApps = true;

  postFixup =
    # Remove thirdparty find modules from VTK in favor of the nixpkgs-supplied ones.
    ''
      rm -rf $dev/lib/cmake/vtk/patches
      rm $dev/lib/cmake/vtk/Find{EXPAT,Freetype,utf8cpp,LibXml2,FontConfig,TBB}.cmake
    ''
    # Libraries are in out, no longer relative to the CMake module prefix.
    + ''
      substituteInPlace $dev/lib/cmake/vtk/*-targets-*.cmake \
        --replace-fail "\''${_IMPORT_PREFIX}/lib/" "$out/lib/" \
        --replace-fail "\''${_IMPORT_PREFIX}/bin/" "$out/bin/"
    ''
    # libvtkglad.so will find and load libGL.so at runtime.
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf --add-rpath ${lib.getLib libGL}/lib $out/lib/libvtkglad.so
    '';

  passthru = {
    inherit
      pythonSupport
      mpiSupport
      ;

    vtkPackages = vtkPackages.overrideScope (
      final: prev: {
        vtk = finalAttrs.finalPackage;
      }
    );

    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
        nativeBuildInputs = lib.optionals withQt6 [
          qt6.wrapQtAppsHook
        ];
      };
    };
  };

  requiredSystemFeatures = [ "big-parallel" ];

  meta = {
    description = "Open source libraries for 3D computer graphics, image processing and visualization";
    homepage = "https://www.vtk.org/";
    changelog = "https://docs.vtk.org/en/latest/release_details/${lib.versions.majorMinor finalAttrs.version}.html";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ qbisi ];
    platforms = lib.platforms.unix;
    cmakeConfigModules = [ "VTK" ];
  };
})
