{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
  testers,
}:
buildDotnetModule (finalAttrs: {
  pname = "paperless-mcp";
  version = "0.7.1";

  src = fetchFromGitHub {
    owner = "barryw";
    repo = "PaperlessMCP";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UAu9G40prqWODTRACKp9ABLqtmlROkf+aCAruvPQy58=";
  };

  projectFile = "PaperlessMCP/PaperlessMCP.csproj";
  nugetDeps = ./paperlessMCP-deps.json;

  dotnet-sdk = dotnetCorePackages.dotnet_10.sdk;
  dotnet-runtime = dotnetCorePackages.dotnet_10.aspnetcore;

  __structuredAttrs = true;

  strictDeps = true;

  doCheck = true;

  # The versionCheckHook is not possible because there is no cli

  passthru = {
    updateScript = nix-update-script { };
    tests = runCommand "paperlessmcp-${finalAttrs.version}-tests" {
      passthru.version = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "grep -aoF '${finalAttrs.version}' ${finalAttrs.finalPackage}/lib/paperlessmcp/PaperlessMCP.dll | head -n1;";
      };
    } "ln -s ${finalAttrs.passthru.tests.version} $out";
  };

  meta = {
    description = "Model Context Protocol server for Paperless-ngx document management";
    homepage = "https://github.com/barryw/PaperlessMCP";
    downloadPage = "https://github.com/barryw/PaperlessMCP";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "PaperlessMCP";
  };
})
