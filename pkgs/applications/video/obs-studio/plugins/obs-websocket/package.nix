{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  asio,
  obs-studio,
  qt6,
  websocketpp,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-websocket";
  version = "4.9.1-compat";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "obsproject";
    repo = "obs-websocket";
    tag = finalAttrs.version;
    hash = "sha256-cHsJxoQjwbWLxiHgIa3Es0mu62vyLCAd1wULeZqZsJM=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    asio
    obs-studio
    qt6.qtbase
    websocketpp
  ];

  dontWrapQtApps = true;

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  meta = {
    description = "Legacy websocket 4.9.1 protocol support for OBS Studio 28 or above";
    homepage = "https://github.com/obsproject/obs-websocket";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
