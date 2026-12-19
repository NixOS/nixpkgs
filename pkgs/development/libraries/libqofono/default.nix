{
  lib,
  replaceVars,
  stdenv,
  fetchFromGitHub,
  gitUpdater,
  testers,
  mobile-broadband-provider-info,
  cmake,
  qtbase,
  qtdeclarative,
}:

let
  qtMajorVersion = lib.versions.major qtbase.version;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "libqofono";
  version = "0.133";

  src = fetchFromGitHub {
    owner = "sailfishos";
    repo = "libqofono";
    tag = finalAttrs.version;
    hash = "sha256-TbF1SvOzmhAfty7oZhiU0+SPqG3vIGWtXiemHIdllDY=";
  };

  patches = [
    (replaceVars ./0001-NixOS-provide-mobile-broadband-provider-info-path.patch {
      mobileBroadbandProviderInfo = mobile-broadband-provider-info;
    })
  ];

  postPatch =
    # Skip tests, they're shock-full of hardcoded FHS paths
    ''
      substituteInPlace CMakeLists.txt \
        --replace-fail 'add_subdirectory(test)' "" \
        --replace-fail 'add_subdirectory(ofonotest)' ""
    ''
    # Replaces paths from the Qt store path to this library's store path.
    + ''
      substituteInPlace plugin/CMakeLists.txt \
        --replace-fail \
          'DESTINATION ''${CMAKE_INSTALL_LIBDIR}/qt''${QT_MAJOR_VERSION}/qml' \
          'DESTINATION ${placeholder "out"}/${qtbase.qtQmlPrefix}'
    '';

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    qtbase
    qtdeclarative
  ];

  # Library
  dontWrapQtApps = true;

  cmakeFlags = [
    (lib.strings.cmakeFeature "QT_MAJOR_VERSION" qtMajorVersion)
  ];

  # See postPatch
  doCheck = false;

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = true;
    };
    updateScript = gitUpdater { };
  };

  meta = {
    description = "Library for accessing the ofono daemon, and declarative plugin for it";
    homepage = "https://git.sailfishos.org/mer-core/libqofono/";
    license = lib.licenses.lgpl21Plus;
    maintainers = [ ];
    platforms = lib.platforms.linux;
    pkgConfigModules = [
      "qofono-qt${qtMajorVersion}"
    ];
  };
})
