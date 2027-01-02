{
  lib,
  stdenv,
  fetchurl,
  cmake,
  ninja,
  qt6Packages,
  protobuf,
  vtk-full,
  testers,
}:
let
  paraviewFilesUrl = "https://www.paraview.org/files";
  doc = fetchurl {
    url = "${paraviewFilesUrl}/v6.2/ParaViewGettingStarted-6.2.1.pdf";
    name = "GettingStarted.pdf";
    hash = "sha256-kCMad6kM2lpISGc5pxiXUlbv8voIe4QVrFwo+mMVooI=";
  };
  examples = fetchurl {
    # see https://gitlab.kitware.com/paraview/paraview-superbuild/-/blob/v6.2.1/versions.cmake?ref_type=tags#L29
    url = "${paraviewFilesUrl}/data/ParaViewTutorialData-20220629.tar.gz";
    hash = "sha256-OCLvWlwhBL9R981zXWZueMyXVeiqbxsmUYcwIu1doQ4=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "paraview";
  version = "6.2.1";

  src = fetchurl {
    url = "${paraviewFilesUrl}/v${lib.versions.majorMinor finalAttrs.version}/ParaView-v${finalAttrs.version}.tar.xz";
    hash = "sha256-VLWaiNXmh5RUBdvPMeJwmoRw5jprbfxwXxpHymCNQ8Q=";
  };

  postPatch = ''
    # When building paraview with external vtk, we can not infer resource_dir
    # from the path of vtk's libraries. Thus hardcoding the resource_dir.
    # See https://gitlab.kitware.com/paraview/paraview/-/issues/23043.
    substituteInPlace Remoting/Core/vtkPVFileInformation.cxx \
      --replace-fail "return resource_dir;" "return \"$out/share/paraview\";"

    # With an external VTK, vtk_module_third_party_internal runs with the
    # CMake 3.12 policies of vtk-config.cmake, so the CMP0076 setting in
    # Library/CMakeLists.txt does not reach VisItLib.
    substituteInPlace Utilities/VisItBridge/Library/VisItLib/CMakeLists.txt \
      --replace-fail "project(VisItBridgePlugin)" "project(VisItBridgePlugin)
    cmake_policy(SET CMP0076 NEW)"

    # VTK::RenderingWebXR is pulled in as an optional dependency of
    # VTK::SerializationManager, but VTK only installs vtkWebXR.h on Emscripten,
    # so its client-server wrappers fail to compile against an external VTK.
    substituteInPlace CMakeLists.txt \
      --replace-fail '  search_dependent_targets(''${vtk_modules})' '  search_dependent_targets(''${vtk_modules})
    list(REMOVE_ITEM vtk_modules VTK::RenderingWebXR)'
  '';

  nativeBuildInputs = [
    cmake
    ninja
    qt6Packages.wrapQtAppsHook
    vtk-full.vtkPackages.python3Packages.pythonRecompileBytecodeHook
  ];

  # propagation required by paraview-config.cmake
  propagatedBuildInputs = [
    qt6Packages.qttools
    qt6Packages.qt5compat
    protobuf
    vtk-full
  ];

  cmakeFlags = [
    (lib.cmakeBool "PARAVIEW_VERSIONED_INSTALL" false)
    (lib.cmakeBool "PARAVIEW_BUILD_WITH_EXTERNAL" true)
    (lib.cmakeBool "PARAVIEW_USE_EXTERNAL_VTK" true)
    (lib.cmakeBool "PARAVIEW_USE_QT" true)
    (lib.cmakeBool "PARAVIEW_USE_MPI" true)
    (lib.cmakeBool "PARAVIEW_USE_PYTHON" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_WEB" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_CATALYST" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_VISITBRIDGE" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_ADIOS2" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_FFMPEG" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_FIDES" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_ALEMBIC" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_LAS" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_GDAL" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_PDAL" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_OPENTURNS" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_MOTIONFX" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_OCCT" true)
    (lib.cmakeBool "PARAVIEW_ENABLE_XDMF3" true)
    # ParaView forces C++17 by default, but abseil-cpp built with C++20
    # (the GCC 16 default) exposes std::*_ordering through protobuf headers.
    (lib.cmakeBool "PARAVIEW_IGNORE_CMAKE_CXX17_CHECKS" true)
    (lib.cmakeFeature "CMAKE_CXX_STANDARD" "20")
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "CMAKE_INSTALL_DOCDIR" "share/paraview/doc")
  ];

  postInstall = ''
    install -Dm644 ${doc} $out/share/paraview/doc/${doc.name}
    mkdir -p $out/share/paraview/examples
    tar --strip-components=1 -xzf ${examples} -C $out/share/paraview/examples
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 ../Qt/Components/Resources/Icons/pvIcon.svg $out/share/icons/hicolor/scalable/apps/paraview.svg
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    ln -s ../Applications/paraview.app/Contents/MacOS/paraview $out/bin/paraview
  '';

  passthru.tests = {
    cmake-config = testers.hasCmakeConfigModules {

      package = finalAttrs.finalPackage;

      nativeBuildInputs = [
        qt6Packages.wrapQtAppsHook
      ];
    };
  };

  meta = {
    description = "3D Data analysis and visualization application";
    homepage = "https://www.paraview.org";
    changelog = "https://www.kitware.com/paraview-${lib.concatStringsSep "-" (lib.versions.splitVersion finalAttrs.version)}-release-notes";
    mainProgram = "paraview";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      guibert
      qbisi
    ];
    cmakeConfigModules = [ "ParaView" ];
  };
})
