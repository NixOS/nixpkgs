{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  wrapGAppsHook3,
  openssl,
  alsa-lib,
  glib,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  dbus,
  yt-dlp,
  ffmpeg,
  glib-networking,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ytm-rs";
  version = "0.1.0-unstable";

  src = fetchFromGitHub {
    owner = "grapedjuice";
    repo = "ytm-rs";
    rev = "f47e4a1d5ee70cdfa5e91bb404c1620e144046ff";
    hash = "sha256-xjryWr6I3Gxy7ysEt5n7zUMVSsnVoOHP8L9WMhLnyBo=";
  };

  cargoHash = "sha256-gMI5DzBuePhrn2qId4BjTP6ZszMNn4XvFGHnTfrWm2I=";

  __structuredAttrs = true;
  OPENSSL_NO_VENDOR = true;

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    openssl
    glib-networking
    glib
    gtk3
    webkitgtk_4_1
    libsoup_3
    dbus
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
  ];

  postInstall = ''
    wrapProgram $out/bin/ytm-rs \
      --prefix PATH : ${
        lib.makeBinPath [
          yt-dlp
          ffmpeg
        ]
      }
  '';

  meta = {
    description = "YouTube Music client written in Rust";
    homepage = "https://github.com/grapedjuice/ytm-rs";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ FireBall82 ];
    mainProgram = "ytm-rs";
    platforms = lib.platforms.linux;
  };
})
