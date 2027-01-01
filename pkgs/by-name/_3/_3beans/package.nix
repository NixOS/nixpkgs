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
  version = "0-unstable-2026-12-27";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Hydr8gon";
    repo = "3Beans";
    rev = "d4771f68c839d8875334498940379ab0a97ce32f";
    hash = "sha256-pAzwImX09PF6mhPwQzkGJQD86Tt3LST8Zb4oFNYshVg=";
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
