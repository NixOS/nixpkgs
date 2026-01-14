{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  nix-update-script,
  shoko,
}:

buildDotnetModule (finalAttrs: {
  pname = "shokofin";
  version = "6.1.1";

  src = fetchFromGitHub {
    owner = "ShokoAnime";
    repo = "Shokofin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m1Y0eqmSkpi+ykvSD8lAXMYtx0FVX2f4Pi3EEjcjhbg=";
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  nugetDeps = ./deps.json;
  projectFile = "Shokofin/Shokofin.csproj";
  dotnetBuildFlags = [ "/p:InformationalVersion=\"channel=stable,tag=${finalAttrs.version}\"" ];
  dotnetInstallFlags = [ "--framework=net10.0" ];

  executables = [ ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      ''v([0-9]+\.[0-9]+\.[0-9]+)$''
    ];
  };

  meta = {
    homepage = "https://github.com/ShokoAnime/Shokofin";
    changelog = "https://github.com/ShokoAnime/Shokofin/releases/tag/v${finalAttrs.version}";
    description = "Shoko anime Jellyfin integration plugin";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ nanoyaki ];
    platforms = lib.intersectLists dotnetCorePackages.sdk_10_0.meta.platforms shoko.meta.platforms;
  };
})
