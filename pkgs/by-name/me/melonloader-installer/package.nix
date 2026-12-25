{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  copyDesktopItems,
  dotnetCorePackages,
  makeDesktopItem,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "melonloader-installer";
  version = "4.4.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "LavaGang";
    repo = "MelonLoader.Installer";
    tag = finalAttrs.version;
    hash = "sha256-6nyrHSD3x5Oh50ckDkWq6Fr3x4BFHsT4mn+N5QGJud4=";
  };

  postPatch = ''
    substituteInPlace \
      Directory.Build.props \
      MelonLoader.Installer/MelonLoader.Installer.csproj \
      --replace-fail '<TargetFramework>net9.0</' '<TargetFramework>net10.0</'

    # disable self-updater
    substituteInPlace MelonLoader.Installer/Updater.cs \
      --replace-fail "Program.Version.Revision > 0" "true"
  '';

  projectFile = "MelonLoader.Installer/MelonLoader.Installer.csproj";
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  nugetDeps = ./deps.json;
  selfContainedBuild = true;

  nativeBuildInputs = [ copyDesktopItems ];

  postInstall = ''
    install -Dm644 Resources/ML_Icon.png $out/share/icons/MelonLoader.Installer.Linux.png
  '';

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.pname;
      desktopName = "MelonLoader Installer";
      exec = finalAttrs.meta.mainProgram;
      comment = finalAttrs.meta.description;
      categories = [
        "Game"
        "Utility"
      ];
      icon = finalAttrs.meta.mainProgram;
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Automated installer for MelonLoader, the universal mod-loader for games built in the Unity Engine";
    homepage = "https://melonwiki.xyz";
    changelog = "https://github.com/LavaGang/MelonLoader.Installer/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ WillemToorenburgh ];
    mainProgram = "MelonLoader.Installer.Linux";
    platforms = [ "x86_64-linux" ];
  };
})
