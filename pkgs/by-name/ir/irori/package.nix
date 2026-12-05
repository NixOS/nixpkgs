{
  lib,
  irori-unwrapped,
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

  extraInstallCommands = ''
    ln -s ${irori-unwrapped}/share $out/share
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

  meta = irori-unwrapped.meta // {
    platforms = [ "x86_64-linux" ];
  };
}
