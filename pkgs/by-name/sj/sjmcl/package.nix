{
  addDriverRunpath,
  alsa-lib,
  desktop-file-utils,
  flite,
  gamemode,
  glfw3-minecraft,
  jdk17,
  jdk21,
  jdk25,
  jdk8,
  lib,
  libGL,
  libjack2,
  libpulseaudio,
  libusb1,
  libx11,
  libxcursor,
  libxext,
  libxrandr,
  libxxf86vm,
  makeWrapper,
  openal,
  pciutils,
  pipewire,
  sjmcl-unwrapped,
  stdenv,
  symlinkJoin,
  udev,
  vulkan-loader,
  xrandr,

  additionalLibs ? [ ],
  additionalPrograms ? [ ],
  jdks ? [
    jdk25
    jdk21
    jdk17
    jdk8
  ],

  curseForgeAPIKey ? null,
}:

let

  runtimeLibs = [
    # openal
    alsa-lib
    libjack2
    libpulseaudio
    openal
    pipewire

    # glfw
    glfw3-minecraft
    libGL
    libx11
    libxcursor
    libxext
    libxrandr
    libxxf86vm

    addDriverRunpath.driverLink
    flite # narrator support
    gamemode.lib # gamemode support
    (lib.getLib stdenv.cc.cc) # lwjgl
    libusb1 # controller support
    udev # oshi
    vulkan-loader # VulkanMod's lwjgl
  ]
  ++ additionalLibs;

  runtimePrograms = [
    desktop-file-utils # Tauri
    pciutils # need lspci
    xrandr # needed for LWJGL [2.9.2, 3) https://github.com/LWJGL/lwjgl/issues/128
  ]
  ++ additionalPrograms;

in

symlinkJoin {
  pname = "sjmcl";
  inherit (sjmcl-unwrapped) version;

  strictDeps = true;
  __structuredAttrs = true;

  paths = [ sjmcl-unwrapped ];

  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    makeWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath jdks}
      ${lib.optionalString (lib.isString curseForgeAPIKey) ''
        --set-default SJMCL_CURSEFORGE_API_KEY ${lib.escapeShellArg curseForgeAPIKey}
      ''}
      ${lib.optionalString stdenv.hostPlatform.isLinux ''
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
        --prefix PATH : "${lib.makeBinPath runtimePrograms}"
      ''}
    )
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/bin

    makeWrapper $out/Applications/SJMCL.app/Contents/MacOS/SJMCL \
        $out/bin/SJMCL \
        "''${makeWrapperArgs[@]}"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/SJMCL "''${makeWrapperArgs[@]}"
  '';

  meta = {
    inherit (sjmcl-unwrapped.meta)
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
