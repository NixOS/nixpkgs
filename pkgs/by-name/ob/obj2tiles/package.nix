{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  versionCheckHook,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "obj2tiles";
  version = "1.12.0";
  src = fetchFromGitHub {
    owner = "OpenDroneMap";
    repo = "Obj2Tiles";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BOBCKaQohM9ChXVBcJoxiVMBBqUsZ6okZOI7QlAECWA=";
  };
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  projectFile = "Obj2Tiles/Obj2Tiles.csproj";
  nugetDeps = ./deps.json;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/Obj2Tiles";
  doInstallCheck = true;
  meta = {
    description = "Converts OBJ files to OGC 3D tiles by performing splitting, decimation and conversion";
    homepage = "https://github.com/OpenDroneMap/Obj2Tiles";
    changelog = "https://github.com/OpenDroneMap/Obj2Tiles/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      mapperfr
      cktiel
    ];
    mainProgram = "Obj2Tiles";
  };
})
