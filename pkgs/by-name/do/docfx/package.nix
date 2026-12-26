{
  lib,
  buildDotnetGlobalTool,
  dotnetCorePackages,
}:

buildDotnetGlobalTool {
  pname = "docfx";
  version = "2.82.0";

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  nugetHash = "sha256-haiUmSqHbpIU0+123+ktaF0OGdVXNeX80TKuyj43jGw=";

  meta = {
    description = "Build your technical documentation site with docfx, with landing pages, markdown, API reference docs for .NET, REST API and more";
    homepage = "https://github.com/dotnet/docfx";
    license = lib.licenses.mit;
    mainProgram = "docfx";
    maintainers = with lib.maintainers; [ semtexerror ];
  };
}
