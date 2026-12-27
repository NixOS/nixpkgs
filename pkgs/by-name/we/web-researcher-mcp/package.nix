{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  go_1_27,
}:

# go.mod requires go >= 1.27.5; nixpkgs' default `go` hasn't caught up yet.
# Drop this override once nixpkgs' default go is >= 1.27.5.
(buildGoModule.override { go = go_1_27; }) (finalAttrs: {
  __structuredAttrs = true;

  pname = "web-researcher-mcp";
  version = "1.54.1";

  src = fetchFromGitHub {
    owner = "zoharbabin";
    repo = "web-researcher-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qqOkD2O3iu/TvPnCERJuo1gRjdao1CBWLUMm1awwkHI=";
  };

  # Pure Go, no C dependencies.
  env.CGO_ENABLED = 0;

  vendorHash = "sha256-1EhlZgm4RjO6/8tvV1h/zCux7ewukJ9tG33v7P+pbQ4=";

  # A developer tool that only generates the Python client.
  excludedPackages = [ "cmd/gen-python-client" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  # The sandbox has no network and no browser. -short skips the tests that
  # download files. -skip leaves out the browser tests and one DNS test.
  checkFlags = [
    "-short"
    "-skip"
    "TestBrowserScrape|TestHeadless|TestRod|TestBrowserNoSandbox|TestLinkVerifier_FailureCauses"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "MCP server that gives AI assistants web search, content extraction, and multi-source research with verifiable citations";
    longDescription = ''
      web-researcher-mcp is a Model Context Protocol (MCP) server that gives AI
      assistants web search, content extraction, academic/patent/SEC filing/
      case-law/economic data lookup, and multi-step research with real, verifiable
      citations. Supports DuckDuckGo (zero-config), Brave,
      Exa, Tavily, and more. Runs over STDIO or HTTP transport.
    '';
    homepage = "https://github.com/zoharbabin/web-researcher-mcp";
    changelog = "https://github.com/zoharbabin/web-researcher-mcp/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ zoharbabin ];
    mainProgram = "web-researcher-mcp";
    platforms = lib.platforms.unix;
  };
})
