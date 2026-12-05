{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "proxy-switchboard-client";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "yueyinqiu";
    repo = "ProxySwitchboard";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KLWhU9NZxJwwc+u76k2b6kTs0a2NX1Oxr4rYMlPljwQ=";
  };

  projectFile = "src/ProxySwitchboard.Client/ProxySwitchboard.Client.csproj";
  dotnet-sdk = dotnetCorePackages.sdk_10_0;

  nugetDeps = ./deps.json;

  strictDeps = true;
  __structuredAttrs = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI client for the ProxySwitchboard proxy server";
    homepage = "https://github.com/yueyinqiu/ProxySwitchboard";
    license = lib.licenses.mit;
    mainProgram = "ProxySwitchboard.Client";
    maintainers = [ lib.maintainers.yueyinqiu ];
    # platforms inherited from dotnet-sdk.
  };
})
