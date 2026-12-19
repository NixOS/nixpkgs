{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeDesktopItem,

  # buildInputs
  alsa-lib,

  # nativeBuildInputs
  copyDesktopItems,
  makeWrapper,
  pkg-config,

  # nativeCheckInputs
  gnupg,

  # nativeInstallCheckInputs
  versionCheckHook,

  # postFixup
  ffmpeg,
  libnotify,
  libpulseaudio,
  mpv,
  pipewire,
  wf-recorder,
  wl-clipboard,
  xclip,
}:

let
  desktopItem = makeDesktopItem {
    name = "kage";
    desktopName = "Kage";
    comment = "TUI XMPP client";
    exec = "kage";
    terminal = true;
    categories = [
      "Network"
      "Chat"
      "InstantMessaging"
    ];
  };
in
buildGoModule (finalAttrs: {
  pname = "kage";
  version = "0.20.0";

  src = fetchFromGitHub {
    owner = "jim-ww";
    repo = "kage";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TPgKI/968IrwSSOOUSDgAX5JqS1G2LACItokXNdqiz4=";
  };

  vendorHash = "sha256-XZIz+lE2/2RlZ9L3ekjJb35RhXfxXyqezKvGuk74tMQ=";

  # dev and go:generate tools, not meant to be installed
  excludedPackages = [
    "devtest"
    "icon/gen"
    "ui/keyname/gen"
  ];

  __structuredAttrs = true;

  ldflags = [
    "-X github.com/jim-ww/kage/version.Version=${finalAttrs.version}"
  ];

  buildInputs = [
    alsa-lib
  ];

  nativeBuildInputs = [
    copyDesktopItems
    makeWrapper
    pkg-config
  ];

  nativeCheckInputs = [
    gnupg
  ];

  checkFlags =
    let
      skippedTests = [
        # needs a non-loopback network interface to gather ICE candidates
        "TestDataChannelCarriesAFile"
        # walks the source tree and trips over the vendor directory
        "TestDOAPCoversCode"
      ];
    in
    [ "-skip=^(${lib.concatStringsSep "|" skippedTests})$" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  desktopItems = [ desktopItem ];

  # miniaudio dlopens libpulse when available and falls back to ALSA
  postFixup = ''
    patchelf --add-rpath ${libpulseaudio}/lib $out/bin/kage
    wrapProgram $out/bin/kage --prefix PATH : ${
      lib.makeBinPath [
        ffmpeg
        libnotify
        mpv
        pipewire
        wf-recorder
        wl-clipboard
        xclip
      ]
    }
  '';

  meta = {
    description = "Terminal XMPP client with E2E encryption and voice calls";
    homepage = "https://github.com/jim-ww/kage";
    changelog = "https://github.com/jim-ww/kage/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ jim-ww ];
    mainProgram = "kage";
  };
})
