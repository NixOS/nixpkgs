{
  lib,
  fetchFromGitHub,
  buildDotnetModule,
  dbus,
  dotnetCorePackages,
  libGL,
  libxkbcommon,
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

  doCheck = true;

  buildType = "Linux";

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
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ps3-disc-dumper";
  };
})
