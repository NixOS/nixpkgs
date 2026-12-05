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
  version = "0.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "barryw";
    repo = "PaperlessMCP";
    rev = "v${finalAttrs.version}";
    hash = "sha256-16r4TB61hrRVQNl6XtPoz72SfBgVo2YRL+9q580Gd7Y=";
  };

  doCheck = true;
  # The `versionCheckHook` is not possible because there is no cli

  projectFile = "PaperlessMCP/PaperlessMCP.csproj";
  nugetDeps = ./paperlessMCP-deps.json;

  dotnet-sdk = dotnetCorePackages.dotnet_10.sdk;
  dotnet-runtime = dotnetCorePackages.dotnet_10.aspnetcore;

  strictDeps = true;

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
