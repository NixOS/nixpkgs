{
  lib,
  stdenv,
  nix-update-script,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  iconConvTools,
  copyDesktopItems,
  libx11,
  libice,
  libsm,
  libxi,
  libxcursor,
  libxext,
  libxrandr,
  libGL,
  freetype,
  glib,
  alsa-lib,
  libjack2,
  pipewire,
  libpulseaudio,
  at-spi2-atk,
  at-spi2-core,
  libxkbcommon,
  wayland,
  fontconfig,
  dbus,
  alsaSupport ? stdenv.hostPlatform.isLinux,
  jackSupport ? stdenv.hostPlatform.isLinux,
  pipewireSupport ? stdenv.hostPlatform.isLinux,
  pulseaudioSupport ? stdenv.hostPlatform.isLinux,
  soundfont-fluid,

  # Path to set ROBUST_SOUNDFONT_OVERRIDE to, essentially the default soundfont used.
  soundfont-path ? "${soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2",
}:
let
  version = "0.40.4";
  buildType = "Release";
in
buildDotnetModule {
  inherit version buildType;

  pname = "ss14-launcher";

  src = fetchFromGitHub {
    owner = "space-wizards";
    repo = "SS14.Launcher";
    tag = "v${version}";
    hash = "sha256-yXgIc3jCeFJ4OdCifIccCO0v20r+EYsDhZZhqC/Vlmc=";
    fetchSubmodules = true;
  };

  __structuredAttrs = true;
  strictDeps = true;

  nugetDeps = ./deps.json;

  passthru.updateScript = nix-update-script { };

  projectFile = [
    "SS14.Loader/SS14.Loader.csproj"
    "SS14.Launcher/SS14.Launcher.csproj"
  ];

  dotnet-sdk = dotnetCorePackages.sdk_10_0;

  executables = [ "SS14.Launcher" ];

  dotnetFlags = [
    "-p:FullRelease=true"
    "-p:RobustILLink=true"
    "-nologo"
  ];

  # Workaround to prevent buildDotnetModule from overriding assembly versions.
  # If this is not done it will break Robust.LoaderApi when connecting to a server!
  # I do not believe there is any way in nix (apart from overrideAttrs) to do this
  preBuild = ''
    version=""
    versionForDotnet=""
  '';

  runtimeDeps = [
    freetype
    glib
    libGL
    libx11
    libice
    libsm
    libxi
    libxcursor
    libxext
    libxrandr
    libxkbcommon
    fontconfig.lib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    at-spi2-atk
    at-spi2-core
    wayland
    dbus
  ]
  ++ lib.optional alsaSupport alsa-lib
  ++ lib.optional jackSupport libjack2
  ++ lib.optional pipewireSupport pipewire
  ++ lib.optional pulseaudioSupport libpulseaudio;

  makeWrapperArgs = [
    "--set"
    "ROBUST_SOUNDFONT_OVERRIDE"
    soundfont-path
  ];

  nativeBuildInputs = [
    iconConvTools
    copyDesktopItems
  ];

  desktopItems = [ "PublishFiles/SS14.desktop" ];

  preInstall = ''
    dotnetInstallPath=$out/lib/SS14.Launcher
  '';

  postInstall = ''
    mkdir -p $out/lib/SS14.Launcher/loader
    cp -r SS14.Loader/bin/${buildType}/*/*/* $out/lib/SS14.Launcher/loader/

    icoFileToHiColorTheme SS14.Launcher/Assets/icon.ico SS14 $out
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p "$out/Applications"
    cp -r "PublishFiles/Space Station 14 Launcher.app" $out/Applications
    ln -fs $out/bin/SS14.Launcher "$out/Applications/Space Station 14 Launcher.app/Contents/MacOS/SS14"

    ln -s "$out/Applications/Space Station 14 Launcher.app/Contents/Resources/Space Station 14.app" "$out/Space Station 14.app"

    # "$out/Space Station 14.app/Contents/MacOS/SS14" loads "../Resources/arm64/bin/SS14.Loader.dll" as the main DLL
    mkdir -p "$out/Space Station 14.app/Contents/Resources/arm64"
    ln -s "$out/lib/SS14.Launcher" "$out/Space Station 14.app/Contents/Resources/arm64/bin"
  '';

  meta = {
    description = "Launcher for Space Station 14, a multiplayer game about paranoia and disaster";
    homepage = "https://spacestation14.com";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.coca ];
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "SS14.Launcher";
    teams = [ lib.teams.gaming ];
  };
}
