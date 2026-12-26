{
  lib,
  fetchFromGitHub,
  buildDotnetModule,
  copyDesktopItems,
  dbus,
  dotnetCorePackages,
  libGL,
  libxkbcommon,
  makeDesktopItem,
  nix-update-script,
  wayland,
}:

buildDotnetModule (finalAttrs: {
  pname = "ps3-disc-dumper";
  version = "4.6.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "13xforever";
    repo = "ps3-disc-dumper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GAqZNecXgvW7N5sdS/PNH7R0qa4ufJUOplu79HLXIpg=";
  };

  nativeBuildInputs = [ copyDesktopItems ];

  doCheck = true;

  postInstall = ''
    install -Dm644 UI.Avalonia/Assets/icon.svg $out/share/icons/hicolor/scalable/apps/ps3-disc-dumper.svg
  '';

  buildType = "Linux";

  desktopItems = [
    (makeDesktopItem {
      name = "ps3-disc-dumper";
      categories = [ "Utility" ];
      comment = finalAttrs.meta.description;
      desktopName = "PS3 Disc Dumper";
      exec = "ps3-disc-dumper";
      icon = "ps3-disc-dumper";
    })
  ];

  # needs network
  disabledTests = [
    "Tests.IrdTests.DiscDecryptionKeyTest"
    "Tests.IrdTests.FileStructureParseTest"
  ];

  dotnet-runtime = dotnetCorePackages.runtime_11_0;
  dotnet-sdk = dotnetCorePackages.sdk_11_0;

  dotnetRestoreFlags = [ "-p:Configuration=Linux" ];

  nugetDeps = ./deps.json;
  projectFile = "UI.Avalonia/UI.Avalonia.csproj";

  # dlopen'd by Avalonia
  runtimeDeps = [
    dbus
    libGL
    libxkbcommon
    wayland
  ];

  testProjectFile = "Tests/Tests.csproj";

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v(\\d+\\.\\d+\\.\\d+)$"
    ];
  };

  meta = {
    description = "Handy utility to make decrypted PS3 disc dumps";
    homepage = "https://github.com/13xforever/ps3-disc-dumper";
    changelog = "https://github.com/13xforever/ps3-disc-dumper/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      evanjs
      gepbird
      Plarpoon
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ps3-disc-dumper";
  };
})
