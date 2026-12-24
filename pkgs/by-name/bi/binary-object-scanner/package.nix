{
  lib,
  fetchFromGitHub,
  buildDotnetModule,
  dotnetCorePackages,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "binary-object-scanner";
  version = "3.3.4";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "SabreTools";
    repo = "BinaryObjectScanner";
    tag = finalAttrs.version;
    hash = "sha256-FiSBJO4ic/KjokUEP0uB1WNfFRcOWH/x0y9yJMKnl4Q=";
  };

  dotnet-runtime = dotnetCorePackages.runtime_9_0;
  dotnet-sdk = dotnetCorePackages.sdk_9_0;

  dotnetFlags = [ "-p:TargetFramework=net9.0" ];

  executables = [
    "ProtectionScan"
    "ExtractionTool"
  ];

  nugetDeps = ./deps.json;

  projectFile = [
    "ProtectionScan/ProtectionScan.csproj"
    "ExtractionTool/ExtractionTool.csproj"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Copy protection, packer, and archive scanner";
    homepage = "https://github.com/SabreTools/BinaryObjectScanner";
    changelog = "https://github.com/SabreTools/BinaryObjectScanner/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hughobrien ];
    platforms = lib.platforms.unix;
    mainProgram = "ProtectionScan";
  };
})
