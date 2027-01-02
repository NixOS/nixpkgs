{
  buildDotnetModule,
  fetchFromGitHub,
  fetchpatch,
  dotnet-sdk_10,
  dotnet-aspnetcore_10,
  nixosTests,
  lib,
  mediainfo,
  rhash,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "shoko";
  version = "6.0.1";

  src = fetchFromGitHub {
    owner = "ShokoAnime";
    repo = "ShokoServer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-349wXoBcKlN1v0xiYCPoiRjpgmSuHrRvKukC7H6g0QM=";
  };

  patches = [
    # Fix `dotnet publish --no-build`. Remove with the next release.
    # https://github.com/ShokoAnime/ShokoServer/issues/1494
    (fetchpatch {
      url = "https://github.com/ShokoAnime/ShokoServer/commit/7d7d7bbe362189e17c7235738c3a21a521e41413.patch";
      hash = "sha256-zxD7P0vq/UwHQRArXxyCWqhOKAfmSf/VIe136Yr9Rsk=";
    })
  ];

  dotnet-sdk = dotnet-sdk_10;
  dotnet-runtime = dotnet-aspnetcore_10;

  nugetDeps = ./deps.json;
  projectFile = "Shoko.CLI/Shoko.CLI.csproj";
  dotnetBuildFlags = "/p:InformationalVersion=\"channel=stable\"";

  executables = [ "Shoko.CLI" ];
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${mediainfo}/bin"
  ];
  runtimeDeps = [ rhash ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        ''v([0-9]+\.[0-9]+\.[0-9]+)$''
      ];
    };

    tests = { inherit (nixosTests) shoko; };
  };

  meta = {
    homepage = "https://github.com/ShokoAnime/ShokoServer";
    changelog = "https://github.com/ShokoAnime/ShokoServer/releases/tag/v${finalAttrs.version}";
    description = "Backend for the Shoko anime management system";
    license = lib.licenses.mit;
    mainProgram = "Shoko.CLI";
    maintainers = with lib.maintainers; [ nanoyaki ];
    inherit (dotnet-sdk_10.meta) platforms;
  };
})
