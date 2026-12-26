{
  addDriverRunpath,
  alsa-lib,
  dbus,
  flite,
  fontconfig,
  gamemode,
  jdk17,
  jdk21,
  jdk25,
  jdk8,
  lib,
  libGL,
  libdecor,
  libjack2,
  libpulseaudio,
  libusb1,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxi,
  libxkbcommon,
  libxrandr,
  libxxf86vm,
  makeWrapper,
  oneclient-unwrapped,
  openal,
  pciutils,
  pipewire,
  stdenv,
  symlinkJoin,
  udev,
  vulkan-loader,
  wayland,
  xrandr,

  additionalLibs ? [ ],
  additionalPrograms ? [ ],
  controllerSupport ? stdenv.hostPlatform.isLinux,
  gamemodeSupport ? stdenv.hostPlatform.isLinux,
  # OneClient installs its own Java on macOS
  jdks ? lib.optionals stdenv.hostPlatform.isLinux [
    jdk25
    jdk21
    jdk17
    jdk8
  ],
  textToSpeechSupport ? stdenv.hostPlatform.isLinux,
}:

assert lib.assertMsg (
  controllerSupport -> stdenv.hostPlatform.isLinux
) "controllerSupport only has an effect on Linux.";

assert lib.assertMsg (
  gamemodeSupport -> stdenv.hostPlatform.isLinux
) "gamemodeSupport only has an effect on Linux.";

assert lib.assertMsg (
  textToSpeechSupport -> stdenv.hostPlatform.isLinux
) "textToSpeechSupport only has an effect on Linux.";

symlinkJoin {
  pname = "oneclient";
  inherit (oneclient-unwrapped) version;

  strictDeps = true;
  __structuredAttrs = true;

  paths = [ oneclient-unwrapped ];

  nativeBuildInputs = [ makeWrapper ];

  makeWrapperArgs =
    let
      runtimeLibs = [
        (lib.getLib stdenv.cc.cc)
        fontconfig
        openal

        # openal
        alsa-lib
        libjack2
        libpulseaudio
        pipewire

        # glfw and sdl3
        dbus
        libGL
        libdecor
        libx11
        libxcb
        libxcursor
        libxext
        libxi
        libxkbcommon
        libxrandr
        libxxf86vm
        wayland

        udev # oshi

        vulkan-loader # vulkan renderers
      ]
      ++ lib.optional textToSpeechSupport flite
      ++ lib.optional controllerSupport libusb1
      ++ additionalLibs;

      runtimePrograms = [
        pciutils # need lspci
        xrandr # needed for LWJGL [2.9.2, 3) https://github.com/LWJGL/lwjgl/issues/128
      ]
      ++ lib.optional gamemodeSupport gamemode
      ++ additionalPrograms;
    in
    [
      "--set"
      "ONECLIENT_DISABLE_AUTOUPDATE"
      "1"

      "--set"
      "ONECLIENT_LAUNCHER_EXE"
      "${placeholder "out"}/bin/oneclient_app"
    ]
    ++ lib.optionals (jdks != [ ]) [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath jdks)
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      "--set"
      "ONECLIENT_DISABLE_JAVA_AUTOINSTALL"
      "1"

      "--set"
      "LD_LIBRARY_PATH"
      "${addDriverRunpath.driverLink}/lib:${lib.makeLibraryPath runtimeLibs}"

      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath runtimePrograms)
    ];

  postBuild = ''
    for program in oneclient_app oneclient; do
      wrapProgram "$out/bin/$program" "''${makeWrapperArgs[@]}"
    done
  '';

  meta = {
    inherit (oneclient-unwrapped.meta)
      description
      homepage
      changelog
      license
      maintainers
      mainProgram
      platforms
      ;
  };
}
