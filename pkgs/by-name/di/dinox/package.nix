{
  lib,
  stdenv,
  ninja,
  pkg-config,
  fetchgit,
  git,
  gettext,
  gnupg,
  gpgme,
  json-glib,
  meson,
  libnice,
  openssl,
  python3,
  glib,
  glib-networking,
  vala,
  qrencode,
  libadwaita,
  gtk4,
  libcanberra,
  libsoup_3,
  libgee,
  libsecret,
  unbound,
  srtp,
  libomemo-c,
  libgcrypt,
  sqlite,
  sqlcipher,
  gnutls,
  gst_all_1,
  cmake,
  icu,
  geoclue2,
  libxml2,
  wayland-protocols,
  wayland-scanner,
  wrapGAppsHook4,
  mosquitto,
  binutils,
  curl,
  file,
  isocodes,
  gnutar,
  wget,
  xz,
  tcl,
  libunwind,
  libva,
  libheif,
  webp-pixbuf-loader,
  ffmpeg,
  readline,
  xauth,
  xvfb,
  webrtc-audio-processing,
}:
let
  inherit (gst_all_1)
    gstreamer
    gst-plugins-base
    gst-libav
    gst-devtools
    gst-plugins-bad
    gst-plugins-ugly
    ;
  gst-plugins-good = gst_all_1.gst-plugins-good.override { gtkSupport = true; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dinox";
  version = "2.4.8";

  __structuredAttrs = true;

  src = fetchgit {
    url = "https://git.dinox.im/dinoxim/dinox.git";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6cZh3KJyktYzyBJ6ZgxiK4avjFwAm+P0pUF+iQ0qheE=";
  };

  strictDeps = true;

  postPatch = ''
    echo ${finalAttrs.version} > VERSION
  '';

  nativeBuildInputs = [
    vala
    meson
    ninja
    pkg-config
    gettext
    git
    cmake
    python3
    wayland-scanner
    wrapGAppsHook4
  ];

  # see https://git.dinox.im/dinoxim/dinox/src/branch/master/docs/internal/BUILD.md for deps
  buildInputs =
    let
      pp = python3.pkgs;
    in
    [
      glib
      glib-networking
      libgee
      gnutls
      gnupg
      gpgme
      gst-plugins-good
      gst-plugins-bad
      gst-plugins-ugly
      gst-libav
      gst-devtools
      json-glib
      libadwaita
      libcanberra
      libgcrypt
      qrencode
      srtp
      libomemo-c
      libsoup_3
      libnice
      libsecret
      geoclue2
      unbound
      openssl
      libxml2
      wayland-protocols
      mosquitto
      sqlite
      sqlcipher
      binutils
      curl
      file
      isocodes
      gnutar
      wget
      xz
      tcl
      libunwind
      libva
      libheif
      webp-pixbuf-loader
      ffmpeg
      readline
      xauth
      xvfb
      gtk4
      gstreamer
      gst-plugins-base
      icu
      webrtc-audio-processing
      # python deps
      pp.dnspython
      pp.cryptography
      pp.h2
    ];

  doCheck = false;

  meta = {
    description = "Secure XMPP messenger for Linux and Windows";
    homepage = "https://dinox.im/";
    downloadPage = "https://git.dinox.im/dinoxim/dinox/releases";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ dynamicgoose ];
    platforms = [ "x86_64-linux" ];
  };
})
