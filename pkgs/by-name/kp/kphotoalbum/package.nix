{
  stdenv,
  fetchurl,
  lib,
  cmake,
  exiv2,
  ffmpeg,
  libvlc,
  kdePackages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kphotoalbum";
  version = "6.1.0";

  src = fetchurl {
    url = "mirror://kde/stable/kphotoalbum/${finalAttrs.version}/kphotoalbum-${finalAttrs.version}.tar.xz";
    hash = "sha256-fznB/B2VriB+Wt6ZxrPrNoJP45AuK1vV4ONpAHYwUlY=";
  };

  # Fix wrong bit shifts when computing MINIMUM_QT6_VERSION_HEX for
  # QT_DISABLE_DEPRECATED_BEFORE: QT_VERSION_CHECK uses (major << 16 | minor << 8 | patch),
  # whereas upstream shifted by 24 and 16 (yielding 0x6060000 instead of 0x60600),
  # disabling Q_ENUMS in Qt 6.12+ and breaking compilation against Phonon headers.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail \
        '"''${MINIMUM_QT6_VERSION_MAJOR} << 24 | ''${MINIMUM_QT6_VERSION_MINOR} << 16 | ''${MINIMUM_QT6_VERSION_PATCH}"' \
        '"''${MINIMUM_QT6_VERSION_MAJOR} << 16 | ''${MINIMUM_QT6_VERSION_MINOR} << 8 | ''${MINIMUM_QT6_VERSION_PATCH}"'
  '';

  env.LANG = "C.UTF-8";

  buildInputs = [
    kdePackages.qtbase
    exiv2
    libvlc
  ];

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
    kdePackages.wrapQtAppsHook
  ];

  # not sure if we really need phonon when we have vlc, but on KDE it's bound to
  # be on the system anyway, so there is no real harm including it
  propagatedBuildInputs = with kdePackages; [
    kconfig
    kiconthemes
    kio
    kxmlgui
    phonon
    purpose
    libkdcraw
  ];

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ffmpeg ])
  ];

  meta = {
    description = "Efficient image organization and indexing";
    homepage = "https://www.kphotoalbum.org/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ peterhoeg ];
    inherit (kdePackages.kconfig.meta) platforms;
  };
})
