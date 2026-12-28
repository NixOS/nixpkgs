{
  lib,
  stdenv,
  fetchFromGitHub,
  buildDotnetModule,
  dotnetCorePackages,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "binary-object-scanner";
  version = "3.10.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "SabreTools";
    repo = "BinaryObjectScanner";
    tag = finalAttrs.version;
    hash = "sha256-V9uFfRpjfeRX8tZ3aPuwp5/TY3mFMby7x4qkkWWWJVY=";
  };

  doCheck = true;

  __darwinAllowLocalNetworking = true;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  dotnet-sdk = dotnetCorePackages.sdk_10_0;

  dotnetFlags = [
    "-p:TargetFramework=net10.0"
    "-p:PublishSingleFile=false"
  ];

  dotnetTestFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--environment"
    "DOTNET_SYSTEM_NET_DISABLEIPV6=1"
  ];

  executables = [ "ProtectionScan" ];
  nugetDeps = ./deps.json;
  projectFile = "ProtectionScan/ProtectionScan.csproj";
  testProjectFile = "BinaryObjectScanner.Test/BinaryObjectScanner.Test.csproj";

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
