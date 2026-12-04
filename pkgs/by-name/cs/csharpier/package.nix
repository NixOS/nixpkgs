{
  buildDotnetGlobalTool,
  lib,
  dotnetCorePackages,
}:

buildDotnetGlobalTool {
  pname = "csharpier";
  version = "1.4.2";
  executables = "csharpier";

  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  dotnet-runtime = dotnetCorePackages.runtime_11_0;

  nugetHash = "sha256-oUqMa388z2Ni4Q3E1pBIVdRwoRVQ5D+3z9WpQ1qops0=";

  meta = {
    description = "Opinionated code formatter for C#";
    homepage = "https://csharpier.com/";
    changelog = "https://github.com/belav/csharpier/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ zoriya ];
    mainProgram = "csharpier";
  };
}
