{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
}:

buildDotnetModule (finalAttrs: {

  strictDeps = true;
  __structuredAttrs = true;

  pname = "source2viewer-cli";
  version = "21.2";

  src = fetchFromGitHub {
    owner = "ValveResourceFormat";
    repo = "ValveResourceFormat";
    tag = finalAttrs.version;
    hash = "sha256-EBvrqNHgfqw3umMkoVwSqoBt4Vr6spf/Z4h01nCOUbY=";
  };

  # Upstream uses the .NET version bundled with the SDK, which would make
  # deps.json outdated on every .NET update. Updated by update.sh.
  postPatch = ''
    substituteInPlace ValveResourceFormat/ValveResourceFormat.csproj \
      --replace-fail '$(BundledNETCoreAppPackageVersion)' '11.0.0'
  '';

  projectFile = "CLI/CLI.csproj";
  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  dotnet-runtime = dotnetCorePackages.runtime_11_0;
  nugetDeps = ./deps.json;

  executables = [ "Source2Viewer-CLI" ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Parser, decompiler, and exporter for Valve's Source 2 resource file format (VRF)";
    homepage = "https://github.com/ValveResourceFormat/ValveResourceFormat";
    changelog = "https://github.com/ValveResourceFormat/ValveResourceFormat/releases/tag/${finalAttrs.version}";
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    license = lib.licenses.mit;
    mainProgram = "Source2Viewer-CLI";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      cr0n
      iedame
    ];
  };
})
