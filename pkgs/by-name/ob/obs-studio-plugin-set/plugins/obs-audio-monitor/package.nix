{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
  libpulseaudio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-audio-monitor";
  version = "0.10.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-audio-monitor";
    tag = finalAttrs.version;
    hash = "sha256-FbKhppwYomGDmp6ZNqiy+iNwSioG+ZO8g2VRxjS8AhY=";
  };

  patches = [
    # Fix Qt version check so Qt::GuiPrivate is only linked on Qt < 6.9
    ./fix-qt-version-check.patch
  ];

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    obs-studio
    qt6.qtbase
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ libpulseaudio ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Plugin for OBS Studio to add an audio monitor filter and dock";
    homepage = "https://github.com/exeldro/obs-audio-monitor";
    maintainers = with lib.maintainers; [ mistyttm ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
