{
  lib,
  stdenv,
  addDriverRunpath,
  alsa-lib,
  bubblewrap,
  flite,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  jdk25,
  jdk17,
  jdk21,
  jdk8,
  jdks ? [
    jdk8
    jdk17
    jdk21
    jdk25
  ],
  libGL,
  libjack2,
  libpulseaudio,
  libxkbcommon,
  modrinth-app-unwrapped,
  pipewire,
  symlinkJoin,
  udev,
  vulkan-loader,
  wayland,
  wrapGAppsHook3,
  libxxf86vm,
  libxrandr,
  libxext,
  libxcursor,
  libx11,
  xdg-dbus-proxy,
  xrandr,
}:

symlinkJoin {
  pname = "modrinth-app";
  inherit (modrinth-app-unwrapped) version;

  paths = [ modrinth-app-unwrapped ];

  strictDeps = true;

  nativeBuildInputs = [
    glib
    wrapGAppsHook3
  ];

  buildInputs = [
    glib-networking
    gsettings-desktop-schemas
  ];

  runtimeDependencies = lib.optionalString stdenv.hostPlatform.isLinux (
    lib.makeLibraryPath [
      addDriverRunpath.driverLink

      # glfw
      libGL
      libx11
      libxcursor
      libxext
      libxrandr
      libxxf86vm

      # sdl3 (Minecraft 26.x)
      libxkbcommon
      wayland

      # lwjgl
      (lib.getLib stdenv.cc.cc)
      vulkan-loader # Minecraft 26.x Vulkan backend

      # narrator support
      flite

      # openal
      alsa-lib
      libjack2
      libpulseaudio
      pipewire

      # oshi
      udev
    ]
  );

  postBuild = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeSearchPath "bin/java" jdks}
      ${lib.optionalString stdenv.hostPlatform.isLinux ''
        --prefix PATH : ${
          lib.makeBinPath [
            bubblewrap
            xdg-dbus-proxy
            xrandr
          ]
        }
        --set LD_LIBRARY_PATH $runtimeDependencies
      ''}
    )

    glibPostInstallHook
    gappsWrapperArgsHook
    wrapGApp "$out/bin/ModrinthApp"
  '';

  meta = {
    inherit (modrinth-app-unwrapped.meta)
      description
      longDescription
      homepage
      license
      maintainers
      mainProgram
      platforms
      broken
      ;
  };
}
