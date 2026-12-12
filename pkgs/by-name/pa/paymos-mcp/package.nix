{
  lib,
  buildNpmPackage,
  fetchzip,
}:

buildNpmPackage (finalAttrs: {
  pname = "paymos-mcp";
  version = "1.12.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://registry.npmjs.org/@paymos/mcp/-/mcp-${finalAttrs.version}.tgz";
    hash = "sha256-TtmwzEPE4KiGFczUJf+x+MIfSy6KU7zcTsBIjzj7Rb0=";
  };

  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-9qiiGWBjxST8b1znNA8jvVGuYS7O29v5ippJZ585yiM=";

  npmFlags = [ "--omit=dev" ];
  npmPackFlags = [ "--ignore-scripts" ];
  dontNpmBuild = true;

  meta = {
    description = "Official Paymos MCP server for stablecoin and gold-backed XAUT payment workflows";
    homepage = "https://paymos.io/docs/mcp";
    changelog = "https://github.com/Paymos-labs/mcp/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ paymos-dev ];
    mainProgram = "paymos-mcp";
  };
})
