{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  meson,
  ninja,
  pkg-config,
  vala,
  gettext,
  wayland-scanner,
  desktop-file-utils,
  wrapGAppsHook4,
  makeWrapper,
  gtk4,
  libadwaita,
  glib,
  glib-networking,
  json-glib,
  libgee,
  libsoup_3,
  libsecret,
  gnutls,
  libseccomp,
  wayland,
  squashfs-tools,
  squashfuse,
  dwarfs,
  zsync-rs,
  appimage-thumbnailer,
  bubblewrap,
  xdg-dbus-proxy,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "app-manager";
  version = "4.0.0-beta7";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kem-a";
    repo = "AppManager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3RYtOu6xKpO/gkgvLbDmOi/7w1RV6R0+ZH/Z1CvyLoM=";
  };

  patches = [
    (fetchpatch {
      url = "https://github.com/kem-a/AppManager/commit/336b15b107984498a4bcf53a60009c3d29b087b1.patch";
      hash = "sha256-qSUhvtFdBwmxe7ApKzRsmqd77ffFrabUR97s2cvAXCw=";
    })
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    gettext
    wayland-scanner
    desktop-file-utils
    wrapGAppsHook4
    makeWrapper
  ];

  buildInputs = [
    gtk4
    libadwaita
    glib
    glib-networking
    json-glib
    libgee
    libsoup_3
    libsecret
    gnutls
    libseccomp
    wayland
  ];

  mesonFlags = [
    "-Dbundle_dwarfs=false"
    "-Dbundle_zsync=false"
    "-Dbundle_unsquashfs=false"
    "-Dbundle_squashfuse=false"
    "-Dseccomp=enabled"
    "-Dwayland_security_context=enabled"
  ];

  dontWrapGApps = true;

  postInstall = ''
    mkdir -p $out/share/thumbnailers
    ln -s ${appimage-thumbnailer}/share/thumbnailers/appimage-thumbnailer.thumbnailer \
      $out/share/thumbnailers/appimage-thumbnailer.thumbnailer
  '';

  postFixup = ''
    wrapProgram $out/bin/app-manager \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "${
        lib.makeBinPath [
          squashfs-tools
          squashfuse
          dwarfs
          zsync-rs
          appimage-thumbnailer
          bubblewrap
          xdg-dbus-proxy
          gtk4
          desktop-file-utils
        ]
      }:/run/wrappers/bin"
  '';

  meta = {
    description = "AppImage installer and manager with a macOS-style drag-and-drop interface";
    homepage = "https://github.com/kem-a/AppManager";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ MuntasirSZN ];
    platforms = lib.platforms.linux;
    mainProgram = "app-manager";
  };
})
