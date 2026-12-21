{
  lib,
  irori-unwrapped,
  makeBinaryWrapper,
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

  nativeBuildInputs = [ makeBinaryWrapper ];

  extraInstallCommands = ''
    mkdir -p $out/share/wayland-sessions
    ln -s ${irori-unwrapped}/share/{applications,icons,metainfo} $out/share
    makeWrapper ${irori-unwrapped}/bin/irori-session $out/bin/irori-session \
      --set IRORI_BIN $out/bin/irori
    substitute {${irori-unwrapped},$out}/share/wayland-sessions/irori-session.desktop \
      --replace-fail ${irori-unwrapped} $out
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

  passthru = { inherit (irori-unwrapped) providedSessions; };

  meta = irori-unwrapped.meta // {
    platforms = lib.platforms.linux;
  };
}
