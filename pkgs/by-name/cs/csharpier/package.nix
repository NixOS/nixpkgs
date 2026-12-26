{
  buildDotnetGlobalTool,
  lib,
  dotnetCorePackages,
}:

buildDotnetGlobalTool {
  pname = "csharpier";
  version = "1.4.3";
  executables = "csharpier";

  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  dotnet-runtime = dotnetCorePackages.runtime_11_0;

  nugetHash = "sha256-Ji7olFfAu56MfAsSjixUbKoDELKnzcwZyz/pj+I6XOw=";

  meta = {
    description = "Opinionated code formatter for C#";
    homepage = "https://csharpier.com/";
    changelog = "https://github.com/belav/csharpier/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ zoriya ];
    mainProgram = "csharpier";
  };
}
