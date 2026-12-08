{
  lib,
  stdenv,
  fetchFromGitHub,
  obs-studio,
  cmake,
  zlib,
  curl,
  dbus,
  pkg-config,
  qt6,
  libmpdclient,
  taglib,
  utf8cpp,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-tuna";
  version = "1.9.12";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
    qt6.wrapQtAppsHook
  ];
  buildInputs = [
    obs-studio
    qt6.qtbase
    zlib
    curl
    dbus
    libmpdclient
    utf8cpp
  ];

  src = fetchFromGitHub {
    owner = "univrsal";
    repo = "tuna";
    tag = finalAttrs.version;
    hash = "sha256-Y7jU3toJgDWf4vvqCmrDGm7q0VL43oTI7ZTlN64CRrM=";
  };

  cmakeFlags = [
    # deps/CMakeLists.txt fetches taglib at configure time and links it statically
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_TAGLIB" "${taglib.src}")
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Song information plugin for obs-studio";
    homepage = "https://github.com/univrsal/tuna";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      shortcord
      mistyttm
    ];
    inherit (obs-studio.meta) platforms;
  };
})
