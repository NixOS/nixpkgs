{
  lib,
  buildFHSEnv,
  vinegar-unwrapped,
}:

buildFHSEnv {
  pname = "vinegar";
  inherit (vinegar-unwrapped) version meta;

  runScript = lib.getExe vinegar-unwrapped;

  targetPkgs =
    pkgs: with pkgs; [
      vinegar-unwrapped
      dbus
      fontconfig
      freetype
      gnutls
      libglvnd
      libpulseaudio
      libunwind
      libv4l
      SDL2
      udev
      vulkan-loader
      libx11
      libxcomposite
      libxcursor
      libxext
      libxfixes
      libxi
      libxrandr
      libxrender
      libxkbcommon
      wayland
      xkeyboard-config
    ];

  extraInstallCommands = ''
    ln -s ${vinegar-unwrapped}/share $out/share
    ln -s ${vinegar-unwrapped}/lib $out/lib
  '';
}
