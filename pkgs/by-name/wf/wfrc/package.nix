{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  coreutils,
  libnotify,
  makeWrapper,
  pulseaudio,
  slurp,
  wf-recorder,
  wl-clipboard,
  wl-screenrec,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "wfrc";
  version = "0.1.5";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Vescrity";
    repo = "wfrc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-M9duZz3nPn6BuleMi0VlkSRAOYHXpq/uizAZvXVIsCI=";
  };

  dontBuild = true;

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    install -Dm0755 wfrc $out/bin/wfrc
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/wfrc \
      --prefix PATH : ${
        lib.makeBinPath [
          coreutils
          libnotify
          pulseaudio
          slurp
          wf-recorder
          wl-clipboard
          wl-screenrec
        ]
      }
  '';

  meta = {
    description = "Simple Wayland screen recorder wrapper for wf-recorder and wl-screenrec";
    longDescription = ''
      A bash script to make screen recording with shortcuts easy. It uses
      wf-recorder or wl-screenrec as the backend and therefore works on niri,
      Hyprland and other wlroots-based Wayland compositors.

      Running it once starts an area selection with slurp and begins the
      recording; running it again stops the recording, copies the video to the
      clipboard and shows a notification. Backends and behaviour are
      configurable through environment variables (WFRC_RECORDER, WFRC_FOLDER,
      WFRC_AUDIO_DEV).
    '';
    inherit (finalAttrs.src.meta) homepage;
    changelog = "https://github.com/Vescrity/wfrc/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.lgpl21Only;
    platforms = lib.platforms.linux;
    mainProgram = "wfrc";
    maintainers = with lib.maintainers; [ o_abreu ];
  };
})
