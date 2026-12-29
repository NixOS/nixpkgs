{
  buildDotnetGlobalTool,
  dotnetCorePackages,
  lib,
}:

buildDotnetGlobalTool {
  pname = "csharprepl";
  nugetName = "CSharpRepl.any";
  version = "0.9.4";

  dotnet-sdk = dotnetCorePackages.sdk_11_0;
  # We're using an SDK here because it's a REPL, and it requires an SDK instead of a runtime
  dotnet-runtime = dotnetCorePackages.sdk_11_0;

  nugetHash = "sha256-RZzJLGyHetNw6yt9ZKNjky0XvC2cZ8j8l64ub3dlMvk=";

  meta = {
    description = "C# REPL with syntax highlighting";
    homepage = "https://fuqua.io/CSharpRepl";
    changelog = "https://github.com/waf/CSharpRepl/blob/main/CHANGELOG.md";
    license = lib.licenses.mpl20;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      _4evy
      thegu5
    ];
    mainProgram = "csharprepl";
  };
}
