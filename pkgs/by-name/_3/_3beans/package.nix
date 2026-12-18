{
  lib,
  stdenv,
  fetchFromGitHub,
  libepoxy,
  wxwidgets_3_3,
  wrapGAppsHook3,
  portaudio,
  pkg-config,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "3beans";
  version = "0-unstable-2026-12-15";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Hydr8gon";
    repo = "3Beans";
    rev = "43b92eb49e9df60c86220ef50f766fc1e8329206";
    hash = "sha256-QZhQZa8KthWpkqtquP4i0Fq4xt+DedPn8mTv9vwfaAQ=";
  };

  nativeBuildInputs = [
    pkg-config
    wxwidgets_3_3
    wrapGAppsHook3
  ];
  buildInputs = [
    libepoxy
    portaudio
  ];

  makeFlags = [
    "DESTDIR=$(out)"
  ];

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  meta = {
    description = "Low-level 3DS emulator";
    homepage = "https://github.com/Hydr8gon/3Beans";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "3beans";
    maintainers = with lib.maintainers; [ annoyingrains ];
  };
})
