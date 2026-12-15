{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "perplexity-mcp";
  version = "0-unstable-2026-12-12";

  src = fetchFromGitHub {
    owner = "perplexityai";
    repo = "modelcontextprotocol";
    rev = "6986216d51d2028f34625cf65055e04f0d5e7096";
    hash = "sha256-nGuKYbqXPKwvhY2VNxIco3+IVdwIvF1zGa8H8Jqf5Q0=";
  };

  npmDepsHash = "sha256-o/IQAIPrvprH+DIsoPZklXdWs6oPh0lQbidJJUddunc=";

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
      ];
    };
  };

  meta = {
    description = "The official MCP server implementation for the Perplexity API Platform";
    homepage = "https://github.com/perplexityai/modelcontextprotocol";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ malik ];
    mainProgram = "perplexity-mcp";
    platforms = lib.platforms.all;
  };
})
