{
  lib,
  fetchFromGitHub,
  buildDotnetModule,
  copyDesktopItems,
  dotnetCorePackages,
  iconConvTools,
  libGL,
  makeDesktopItem,
  nix-update-script,
  xdg-utils,
}:

buildDotnetModule (finalAttrs: {
  pname = "buildlauncher";
  version = "1.20.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "fgsfds";
    repo = "BuildLauncher";
    tag = finalAttrs.version;
    hash = "sha256-Myx3WaiyU4y5EHMHRJrJ6ZO3qu1gFZ9fDSOVlo19mU0=";
  };

  postPatch = ''
    substituteInPlace src/Avalonia.Desktop/Avalonia.Desktop.csproj \
      --replace-fail '<PackageReference Include="AvaloniaUI.DiagnosticsSupport"/>' ""

    substituteInPlace src/Avalonia.Desktop/Program.cs \
      --replace-fail \
        'Directory.SetCurrentDirectory(AppDomain.CurrentDomain.BaseDirectory);' \
        'Directory.SetCurrentDirectory(Directory.CreateDirectory(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData, Environment.SpecialFolderOption.Create), "BuildLauncher")).FullName);'

    substituteInPlace src/Avalonia.Desktop/ViewModels/AboutViewModel.cs \
      --replace-fail \
        '_ = CheckForUpdateAsync(CancellationToken.None);' \
        'CurrentUpdateState = UpdateState.UpToDate;'

    substituteInPlace src/Avalonia.Desktop/Pages/AboutPage.axaml \
      --replace-fail \
        'Command="{Binding CheckOrInstallUpdateCommand}"' \
        'IsVisible="False"'
  '';

  nativeBuildInputs = [
    copyDesktopItems
    iconConvTools
  ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    for project in "''${dotnetTestProjectFiles[@]}"; do
      dotnet test --project "$project" --configuration Release --runtime "$dotnetRuntimeIds" --no-build
    done

    runHook postCheck
  '';

  postInstall = ''
    icoFileToHiColorTheme src/Avalonia.Desktop/icon.ico buildlauncher $out
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "buildlauncher";
      categories = [ "Game" ];
      comment = finalAttrs.meta.description;
      desktopName = "BuildLauncher";
      exec = "BuildLauncher";
      icon = "buildlauncher";
      startupWMClass = "BuildLauncher";
    })
  ];

  dotnet-runtime = dotnetCorePackages.runtime_11_0;
  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  executables = [ "BuildLauncher" ];

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [ xdg-utils ])
  ];

  nugetDeps = ./deps.json;
  projectFile = "src/Avalonia.Desktop/Avalonia.Desktop.csproj";
  runtimeDeps = [ libGL ];

  testProjectFile = [
    "src/Tests.Unit/Tests.Unit.csproj"
    "src/Tests.Unit.Sequential/Tests.Unit.Sequential.csproj"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Frontend for Build Engine games";
    homepage = "https://github.com/fgsfds/BuildLauncher";
    changelog = "https://github.com/fgsfds/BuildLauncher/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
      binaryNativeCode
    ];
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "BuildLauncher";
  };
})
