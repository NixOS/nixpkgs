{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "mcp-hub";
  version = "5.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ravitemer";
    repo = "mcp-hub";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YfGvWx/SGmfJMTYB28Edk2Wm+hQtOMRDo3vpL9H9f18=";
  };

  npmDepsHash = "sha256-8LTgnKKgEQWUhYjOp8lUxY973z/oPTar2BpURxE+1vA=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Centralized manager for Model Context Protocol (MCP) servers";
    homepage = "https://github.com/ravitemer/mcp-hub";
    changelog = "https://github.com/ravitemer/mcp-hub/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    teams = [ lib.teams.neovim ];
    mainProgram = "mcp-hub";
  };
})
