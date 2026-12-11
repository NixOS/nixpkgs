{
  fetchFromGitHub,
  bubblewrap,
  fontconfig,
  gdk-pixbuf,
  gettext,
  gobject-introspection,
  gtk3,
  isocodes,
  libseccomp,
  meson,
  ninja,
  pkg-config,
  pulseaudio,
  python3,
  lib,
  replaceVars,
  stdenv,
  systemdLibs,
  xkeyboard_config,
  libxrandr,
  libxext,
  libxkbfile,
  wrapGAppsHook3,
  glib,
  # bubblewrap sandbox is only supported on x86_64 and aarch64
  # https://github.com/linuxmint/cinnamon-desktop/blob/e8066dc2bfb7d115636516f3ec2ed76be4ecc088/meson.build#L53
  enableBubblewrap ? stdenv.hostPlatform.isx86_64 || stdenv.hostPlatform.isAarch64,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cinnamon-desktop";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "6.8.1";
=======
<<<<<<< HEAD
  version = "6.8.1";
=======
  version = "6.8.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "6.8.3";
=======
  version = "6.8.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "cinnamon-desktop";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-queTutRSY/VLOOMvw5sylfDQKpMfpXfh7sPAfPreRtc=";
=======
<<<<<<< HEAD
    hash = "sha256-queTutRSY/VLOOMvw5sylfDQKpMfpXfh7sPAfPreRtc=";
=======
    hash = "sha256-KfGqB9XD5xAhuBO38rKifDkctdOKvUU5DSR0vs9Zt7Q=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-KfGqB9XD5xAhuBO38rKifDkctdOKvUU5DSR0vs9Zt7Q=";
=======
    hash = "sha256-queTutRSY/VLOOMvw5sylfDQKpMfpXfh7sPAfPreRtc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    (replaceVars ./bubblewrap-paths.patch {
      bubblewrap_bin = "${bubblewrap}/bin/bwrap";
      inherit (builtins) storeDir;
    })
  ];

  outputs = [
    "out"
    "dev"
  ];

  propagatedBuildInputs = [
    glib
    gtk3
    pulseaudio
  ];

  buildInputs = [
    bubblewrap
    fontconfig
    gdk-pixbuf
    isocodes
    systemdLibs
    xkeyboard_config
    libseccomp
    libxkbfile
    libxext
    libxrandr
  ];

  nativeBuildInputs = [
    meson
    ninja
    python3
    wrapGAppsHook3
    gettext
    pkg-config
    gobject-introspection
  ];

  postPatch = ''
    chmod +x install-scripts/meson_install_schemas.py # patchShebangs requires executable file
    patchShebangs install-scripts/meson_install_schemas.py
    sed "s|/usr/share|/run/current-system/sw/share|g" -i ./schemas/* # NOTE: unless this causes a circular dependency, we could link it to cinnamon/share/cinnamon
  '';

  mesonFlags = [
    (lib.mesonEnable "bubblewrap" enableBubblewrap)
  ];

  meta = {
    homepage = "https://github.com/linuxmint/cinnamon-desktop";
    description = "Library and data for various Cinnamon modules";

    longDescription = ''
      The libcinnamon-desktop library provides API shared by several applications
      on the desktop, but that cannot live in the platform for various
      reasons. There is no API or ABI guarantee, although we are doing our
      best to provide stability. Documentation for the API is available with
      gtk-doc.
    '';

    license = [
      lib.licenses.gpl2
      lib.licenses.lgpl2
    ];
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
