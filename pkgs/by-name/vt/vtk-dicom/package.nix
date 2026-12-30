{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  vtk,
  gdcm,
  testers,
  vtk-dicom,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vtk-dicom";
  version = "0.8.17";

  src = fetchFromGitHub {
    owner = "dgobbi";
    repo = "vtk-dicom";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1lI2qsV4gymWqjeouEHZ5FRlmlh9vimH7J5rzA+eOds=";
  };

  patches = [
    # https://github.com/dgobbi/vtk-dicom/commit/cf3e2a46e3d4ec1523298bc1a4aa12105bef6432
    ./qualify-cout.patch
    # https://github.com/dgobbi/vtk-dicom/commit/e1e58f4b838c1c3ad048f190429ce5be814a4966
    ./vtk-9.6-file-pattern.patch
    # https://github.com/dgobbi/vtk-dicom/commit/d1e25090f354542d7bd85c08ee36d8dc22bbbcd8
    ./add-missing-iostream.patch
    # vtkAlgorithm::Update() returns bool since VTK 9.7
    ./vtk-9.7-update-returns-bool.patch
  ];

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    vtk
    gdcm
  ];

  cmakeFlags = [
    (lib.cmakeBool "USE_GDCM" true)
    (lib.cmakeBool "DICOM_VERSIONED_INSTALL" false)
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeFeature "CMAKE_INSTALL_BINDIR" "bin")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
  ]
  ++ lib.optionals finalAttrs.finalPackage.doCheck [
    # vtkBool does not accept TRUE, we have to use STRING "ON"
    (lib.cmakeFeature "BUILD_TESTING" "ON")
  ];

  doCheck = true;

  passthru.tests = {
    python = vtk-dicom.override {
      vtk = vtk.override { pythonSupport = true; };
    };

    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "DICOM for VTK";
    homepage = "https://github.com/dgobbi/vtk-dicom";
    changelog = "https://github.com/dgobbi/vtk-dicom/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      qbisi
      bcdarwin
    ];
    platforms = lib.platforms.unix;
    cmakeConfigModules = [ "DICOM" ];
  };
})
