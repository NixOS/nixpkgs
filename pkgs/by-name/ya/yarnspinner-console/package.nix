{
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:
buildDotnetModule (finalAttrs: {
  pname = "yarnspinner-console";
  version = "3.3.4";

  src = fetchFromGitHub {
    owner = "YarnSpinnerTool";
    repo = "YarnSpinner-Console";
    rev = "v${finalAttrs.version}";
    hash = "sha256-L2v3mhnJaf6jbZnrYz9HGqJEBKt6RNGDnaNrFhG9Yus=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  postPatch = ''
    substituteInPlace src/YarnSpinner.Console/ysc.csproj \
      --replace-fail '<TargetFramework>net9.0</' '<TargetFramework>net10.0</'
  '';

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;
  projectFile = "src/YarnSpinner.Console/ysc.csproj";
  nugetDeps = ./deps.json;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "The command line tool for working with Yarn Spinner";
    homepage = "https://github.com/YarnSpinnerTool/YarnSpinner-Console";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "ysc";
    maintainers = with lib.maintainers; [ musjj ];
  };
})
