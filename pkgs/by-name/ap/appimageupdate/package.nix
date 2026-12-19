{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  pkg-config,
  qt5,
  zsync2,
  libcpr,
  libgcrypt,
  libappimage,
  argagg,
  nlohmann_json,
  gpgme,
  appimageupdate-qt,
  withQtUI ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "appimageupdate";
  version = "2.0.0-alpha-1-20251018";

  src = fetchFromGitHub {
    owner = "AppImageCommunity";
    repo = "AppImageUpdate";
    rev = finalAttrs.version;
    hash = "sha256-S3MRBTtPc4S6lqvAZpbZFgOVgsX6GpHZ8PkwEtipT1M=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'env LC_ALL=C date -u "+%Y-%m-%d %H:%M:%S %Z"' 'bash -c "echo 1970-01-01 00:00:01 UTC"' \
      --replace-fail 'git rev-parse --short HEAD' 'bash -c "echo unknown"' \
      --replace-fail '<local dev build>' '<nixpkgs build>'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optionals withQtUI [
    qt5.wrapQtAppsHook
  ];

  buildInputs = [
    zsync2
    libcpr
    libgcrypt
    libappimage
    argagg
    nlohmann_json
    gpgme
  ]
  ++ lib.optionals withQtUI [
    qt5.qtbase
  ];

  cmakeFlags = [
    (lib.cmakeBool "USE_SYSTEM_ZSYNC2" true)
    (lib.cmakeBool "USE_SYSTEM_LIBAPPIMAGE" true)
    (lib.cmakeBool "BUILD_QT_UI" withQtUI)
  ];

  dontWrapQtApps = true;

  postInstall = lib.optionalString withQtUI ''
    install -Dm644 ../resources/AppImageUpdate.desktop -t $out/share/applications
    install -Dm644 ../resources/appimage.png -t $out/share/icons/hicolor/128x128/apps
  '';

  preFixup = lib.optionalString withQtUI ''
    wrapQtApp "$out/bin/AppImageUpdate"
  '';

  passthru.tests = {
    inherit appimageupdate-qt;
  };

  meta = {
    description = "Update AppImages using information embedded in the AppImage itself";
    homepage = "https://github.com/AppImageCommunity/AppImageUpdate";
    license = lib.licenses.mit;
    mainProgram = if withQtUI then "AppImageUpdate" else "appimageupdatetool";
    maintainers = with lib.maintainers; [ aleksana ];
    platforms = lib.platforms.linux;
  };
})
