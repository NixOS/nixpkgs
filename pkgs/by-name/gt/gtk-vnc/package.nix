{
  lib,
  stdenv,
  fetchurl,
  meson,
  ninja,
  gobject-introspection,
  gnutls,
  cairo,
  glib,
  pkg-config,
  cyrus_sasl,
  pulseaudioSupport ? stdenv.hostPlatform.isLinux,
  libpulseaudio,
  gmp,
  gtk3,
  vala,
  gettext,
  perl,
  python3,
  gi-docgen,
  gnome,
  gdk-pixbuf,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gtk-vnc";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.6.0";
=======
<<<<<<< HEAD
  version = "1.6.0";
=======
  version = "1.6.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.6.1";
=======
  version = "1.6.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  outputs = [
    "out"
    "bin"
    "man"
    "dev"
    "devdoc"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/gtk-vnc/${lib.versions.majorMinor finalAttrs.version}/gtk-vnc-${finalAttrs.version}.tar.xz";
<<<<<<< HEAD
<<<<<<< HEAD
    sha256 = "DhoQI/GRqELplOXRAFO74OdtX1+57C61JeL4/epXNH8=";
=======
<<<<<<< HEAD
    sha256 = "DhoQI/GRqELplOXRAFO74OdtX1+57C61JeL4/epXNH8=";
=======
    sha256 = "qevHjm1mLHGs4Ky5ULC/oJbi03Qn99f4GqwtLOlvjaQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    sha256 = "qevHjm1mLHGs4Ky5ULC/oJbi03Qn99f4GqwtLOlvjaQ=";
=======
    sha256 = "DhoQI/GRqELplOXRAFO74OdtX1+57C61JeL4/epXNH8=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    gobject-introspection
    vala
    gettext
    perl # for pod2man
    python3
    gi-docgen
  ];

  buildInputs = [
    gnutls
    cairo
    gdk-pixbuf
    zlib
    glib
    gmp
    cyrus_sasl
    gtk3
  ]
  ++ lib.optionals pulseaudioSupport [
    libpulseaudio
  ];

  mesonFlags = lib.optionals (!pulseaudioSupport) [
    "-Dpulseaudio=disabled"
  ];

  postFixup = ''
    # Cannot be in postInstall, otherwise _multioutDocs hook in preFixup will move right back.
    moveToOutput "share/doc" "$devdoc"
  '';

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "gtk-vnc";
      versionPolicy = "none";
    };
  };

  meta = {
    description = "GTK VNC widget";
    homepage = "https://gitlab.gnome.org/GNOME/gtk-vnc";
    license = lib.licenses.lgpl2Plus;
    maintainers = with lib.maintainers; [
      raskin
    ];
    platforms = lib.platforms.unix;
    mainProgram = "gvnccapture";
  };
})
