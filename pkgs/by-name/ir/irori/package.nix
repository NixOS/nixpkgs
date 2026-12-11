{
  lib,
  irori-unwrapped,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  makeBinaryWrapper,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  makeBinaryWrapper,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  steam,
  extraEnv ? { },
  extraLibraries ? pkgs: [ ],
  extraPkgs ? pkgs: [ ],
  extraProfile ? "",
}:

steam.buildRuntimeEnv {
  inherit (irori-unwrapped) version;
  inherit extraProfile;

  pname = "irori";

  # FUSE can't mount inside bwrap
  extraEnv = {
    APPIMAGE_EXTRACT_AND_RUN = "1";
  }
  // extraEnv;

<<<<<<< HEAD
<<<<<<< HEAD
  extraInstallCommands = ''
    ln -s ${irori-unwrapped}/share $out/share
=======
<<<<<<< HEAD
<<<<<<< HEAD
  extraInstallCommands = ''
    ln -s ${irori-unwrapped}/share $out/share
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [ makeBinaryWrapper ];

  extraInstallCommands = ''
    mkdir -p $out/share/wayland-sessions
    ln -s ${irori-unwrapped}/share/{applications,icons,metainfo} $out/share
    makeWrapper ${irori-unwrapped}/bin/irori-session $out/bin/irori-session \
      --set IRORI_BIN $out/bin/irori
    substitute {${irori-unwrapped},$out}/share/wayland-sessions/irori-session.desktop \
      --replace-fail ${irori-unwrapped} $out
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  extraInstallCommands = ''
    ln -s ${irori-unwrapped}/share $out/share
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  extraLibraries =
    pkgs:
    with pkgs;
    [
      alsa-lib
      cups
      dbus
      fontconfig
      freetype
      glib
      gnutls
      gst_all_1.gst-libav
      gst_all_1.gst-plugins-bad
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-ugly
      gst_all_1.gstreamer
      krb5
      libpulseaudio
      libusb1
      libv4l
      libxcomposite
      libxcursor
      libxi
      libxinerama
      libxkbcommon
      libxrandr
      libxrender
      libxxf86vm
      ocl-icd
      sdl2-compat
    ]
    ++ extraLibraries pkgs;

  extraPkgs = pkgs: [ irori-unwrapped ] ++ extraPkgs pkgs;
  privateTmp = false;
  runScript = lib.getExe irori-unwrapped;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  passthru = { inherit (irori-unwrapped) providedSessions; };

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  passthru = { inherit (irori-unwrapped) providedSessions; };

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = irori-unwrapped.meta // {
    platforms = [ "x86_64-linux" ];
  };
}
