{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  curl,
  jq,
  nix-update-script,
  unzip,
}:

buildDotnetModule (finalAttrs: {
  pname = "steam-lancache-prefill";
  version = "3.7.3";

  src = fetchFromGitHub {
    owner = "tpill90";
    repo = "steam-lancache-prefill";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OK54ouMB4Q4qXWG6HvU0N4ZU5Ipuo8H8AvYL7SJPXls=";
    fetchSubmodules = true;
  };

  projectFile = "SteamPrefill/SteamPrefill.csproj";
  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  executables = [ "SteamPrefill" ];

  patches = [ ./current-dir-config.patch ];

  postPatch = ''
    substituteInPlace \
      LancachePrefill.Common/dotnet/LancachePrefill.Common.csproj \
      SteamPrefill/SteamPrefill.csproj \
      --replace-fail '<TargetFramework>net8.0</' '<TargetFramework>net10.0</'
    substituteInPlace global.json \
      --replace-fail '"8.0.100"' '"10.0.100"'
  '';

  nativeBuildInputs = [
    curl
    jq
    unzip
  ];

  postInstall = ''
    rm -rf $out/lib/steam-lancache-prefill/update.sh
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Automatically fills a Lancache with games from Steam";
    homepage = "https://github.com/tpill90/steam-lancache-prefill";
    changelog = "https://github.com/tpill90/steam-lancache-prefill/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rhoriguchi ];
    mainProgram = "SteamPrefill";
    platforms = lib.platforms.all;
  };
})
