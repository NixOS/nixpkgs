{
  lib,
  fetchFromGitHub,
  buildDotnetModule,
  copyDesktopItems,
  dotnetCorePackages,
  gtk3,
  icoutils,
  makeDesktopItem,
  nix-update-script,
  wrapGAppsHook3,
}:

buildDotnetModule (finalAttrs: {
  pname = "alttpr-opentracker";
  version = "1.8.7-pre-unstable-2026-02-19";

  src = fetchFromGitHub {
    owner = "trippsc2";
    repo = "opentracker";
    rev = "2f5e05b1b5b09005d741257105118e32f163a873";
    hash = "sha256-L1DBnJa8V2W+GsnvfYui5R62UAlCC/LcREYxctMVbDQ=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    copyDesktopItems
    icoutils
    wrapGAppsHook3
  ];

  doCheck = true;

  postInstall = ''
    icotool --icon -x src/OpenTracker/triforce.ico
    for size in 16 24 32 48 64; do
      install -Dm644 triforce_*_''${size}x''${size}x32.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/alttpr-opentracker.png
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "alttpr-opentracker";
      categories = [ "Game" ];
      comment = finalAttrs.meta.description;
      desktopName = "OpenTracker";
      exec = "OpenTracker";
      icon = "alttpr-opentracker";
    })
  ];

  # stale upstream tests
  disabledTests = [
    "OpenTracker.UnitTests.Models.AutoTracking.SNESConnectors.Requests.GetDeviceInfoRequestTests.ProcessResponseAndReturnResults_ShouldThrowException_WhenDataDoesNotContainResults"
    "OpenTracker.UnitTests.Models.AutoTracking.SNESConnectors.Requests.GetDevicesRequestTests.ProcessResponseAndReturnResults_ShouldThrowException_WhenDataDoesNotContainResults"
    "OpenTracker.UnitTests.Models.Dungeons.Nodes.Factories.SPDungeonNodeFactoryTests.PopulateNodeConnections_ShouldCreateExpectedBossConnections"
    "OpenTracker.UnitTests.Models.Dungeons.Nodes.Factories.SPDungeonNodeFactoryTests.PopulateNodeConnections_ShouldCreateExpectedComplexConnections"
    "OpenTracker.UnitTests.Models.Dungeons.Nodes.Factories.SPDungeonNodeFactoryTests.PopulateNodeConnections_ShouldCreateExpectedItemConnections"
    "OpenTracker.UnitTests.Models.Dungeons.Nodes.Factories.SPDungeonNodeFactoryTests.PopulateNodeConnections_ShouldCreateExpectedKeyDoorConnections"
    "OpenTracker.UnitTests.Models.Dungeons.Nodes.Factories.SPDungeonNodeFactoryTests.PopulateNodeConnections_ShouldCreateExpectedNoRequirementConnections"
    "OpenTracker.UnitTests.Models.Nodes.Factories.SLightWorldConnectionFactoryTests.GetNodeConnections_ShouldReturnExpectedValue"
    "OpenTracker.UnitTests.Models.Sections.Factories.ItemSectionFactoryTests.GetItemSection_ShouldReturnExpected"
    "OpenTracker.UnitTests.Models.UndoRedo.Connections.AddConnectionTests.CanExecute_ShouldReturnFalse_WhenConnectionCollectionContainsConnection"
    "OpenTracker.UnitTests.Models.UndoRedo.Connections.AddConnectionTests.CanExecute_ShouldReturnTrue_WhenConnectionCollectionContainsReturnsFalse"
    "OpenTracker.UnitTests.Models.UndoRedo.Connections.AddConnectionTests.ExecuteDo_ShouldCallAddOnConnectionCollection"
    "OpenTracker.UnitTests.Models.UndoRedo.Connections.AddConnectionTests.ExecuteUndo_ShouldRemoveConnectionFromConnectionCollection"
    "OpenTracker.UnitTests.Models.UndoRedo.Connections.RemoveConnectionTests.ExecuteDo_ShouldCallRemoveOnConnectionCollection"
    "OpenTracker.UnitTests.Models.UndoRedo.Connections.RemoveConnectionTests.ExecuteUndo_ShouldAddConnectionFromConnectionCollection"
  ];

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  executables = [ "OpenTracker" ];
  nugetDeps = ./deps.json;
  projectFile = "src/OpenTracker/OpenTracker.csproj";
  # file dialog fallback
  runtimeDeps = [ gtk3 ];
  testProjectFile = "tests/OpenTracker.UnitTests/OpenTracker.UnitTests.csproj";
  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Tracking application for A Link to the Past Randomizer";
    homepage = "https://github.com/trippsc2/OpenTracker";
    license = lib.licenses.mit;

    sourceProvenance = with lib.sourceTypes; [
      fromSource
      # deps
      binaryBytecode
      binaryNativeCode
    ];

    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "OpenTracker";
  };
})
