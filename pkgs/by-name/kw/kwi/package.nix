{
  lib,
  stdenv,
  fetchurl,

  pkg-config,
  cmake,
  ninja,

  kdePackages,
  libghostty-vt,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kwi";
  version = "0.2.0";

  src = fetchurl {
    url = "mirror://kde/stable/kwi/${finalAttrs.version}/kwi-${finalAttrs.version}.tar.xz";
    hash = "sha256-z35/hSx4r/dtVaZQZJNi5Jg7dFfgTF/LCFrsxYCnrsY=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  doCheck = false; # Requires dbus with a session.conf
  doInstallCheck = true;
  separateDebugInfo = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ]
  ++ (with kdePackages; [
    wrapQtAppsHook
  ]);

  buildInputs = [
    libghostty-vt
  ]
  ++ (with kdePackages; [
    extra-cmake-modules
    kdbusaddons
    kio
    kirigami
    kirigami-addons
    kirigami-app-components
    knotifications
    kparts
    kpty
    kwindowsystem
    kxmlgui
    qtquick3d
  ]);

  meta = {
    description = "Modern and fast terminal for KDE Plasma and other desktops";
    homepage = "https://apps.kde.org/kwi/";
    changelog = "https://apps.kde.org/kwi/#${finalAttrs.version}";
    license =
      with lib.licenses;
      (AND [
        # libs
        (OR [
          lgpl21Only
          lgpl3Only
          lgpl3Plus # KDE-Accepted-LGPL
        ])
        # app
        (OR [
          gpl2Only
          gpl3Only
          gpl3Plus # KDE-Accepted-GPL
        ])
      ]);
    maintainers = with lib.maintainers; [ sandarukasa ];
    mainProgram = "kwi";
    platforms = lib.intersectLists libghostty-vt.meta.platforms kdePackages.kwindowsystem.meta.platforms; # crude approximation
  };
})
