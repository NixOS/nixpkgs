{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  jq,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "mediawiki-mcp-server";
  version = "0.25.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ProfessionalWiki";
    repo = "MediaWiki-MCP-Server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9R+OqTE9nyPVigMZwTvOXVj+TBvsZe0bQk7dJu1Ri5M=";
  };

  nativeBuildInputs = [
    jq
  ];

  # Disable the prepare script that runs after `npm install`,
  # because it tries to access paths outside the sandbox and we do not need it
  preBuild = ''
    jq 'del(.scripts.prepare)' package.json > package.json.tmp
    mv package.json.tmp package.json
  '';

  npmDepsHash = "sha256-z9oFEIBZ/El7eHJBnVGNIqP6R/SjY3WZnU/b6/ELlWI=";

  npmBuildScript = "build";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Model Context Protocol server for MediaWiki";
    homepage = "https://github.com/ProfessionalWiki/MediaWiki-MCP-Server";
    changelog = "https://github.com/ProfessionalWiki/MediaWiki-MCP-Server/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ malik ];
    mainProgram = "mediawiki-mcp-server";
  };
})
