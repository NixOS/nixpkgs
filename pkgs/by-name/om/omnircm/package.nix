{
  lib,
  fetchFromGitHub,
  buildDotnetModule,
  copyDesktopItems,
  dotnetCorePackages,
  imagemagick,
  libGL,
  libusb1,
  makeDesktopItem,
  nix-update-script,
  udevCheckHook,
}:

buildDotnetModule (finalAttrs: {
  pname = "omnircm";
  version = "1.1.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "DefenderOfHyrule";
    repo = "OmniRCM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u3xeBibPUTepAl3SZpuSI2s4y8pU60zlMCO5p7FHzMQ=";
  };

  postPatch = ''
    substituteInPlace MainWindow.axaml.cs \
      --replace-fail '_ = CheckForUpdateAsync();' ""
    substituteInPlace AutostartManager.cs \
      --replace-fail 'Exec=\"{Environment.ProcessPath}\"' 'Exec=OmniRCM'
    substituteInPlace rcm/DesktopLauncherInstaller.cs \
      --replace-fail 'Exec=\"{exe}\"' 'Exec=OmniRCM'
  '';

  nativeBuildInputs = [
    copyDesktopItems
    imagemagick
  ];

  runtimeDeps = [
    libGL
    libusb1
  ];

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  projectFile = "OmniRCM.csproj";
  nugetDeps = ./deps.json;

  executables = [ "OmniRCM" ];

  postInstall = ''
    mkdir -p $out/lib/udev/rules.d $out/share/icons/hicolor/512x512/apps
    echo 'SUBSYSTEMS=="usb", ATTRS{manufacturer}=="NVIDIA Corp.", ATTRS{product}=="APX", MODE="0666"' \
      > $out/lib/udev/rules.d/70-switch.rules
    magick Assets/icon.png -resize 512x512 $out/share/icons/hicolor/512x512/apps/omnircm.png
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ udevCheckHook ];

  desktopItems = [
    (makeDesktopItem {
      name = "omnircm";
      exec = "OmniRCM";
      desktopName = "OmniRCM";
      comment = "Nintendo Switch RCM payload injector";
      icon = "omnircm";
      categories = [ "Utility" ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Payload injector for the Nintendo Switch";
    homepage = "https://github.com/DefenderOfHyrule/OmniRCM";
    changelog = "https://github.com/DefenderOfHyrule/OmniRCM/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ hypnoticocelot ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "OmniRCM";
  };
})
