{
  lib,
  buildNpmPackage,
  makeWrapper,
  nodejs_26,
  version,
  src,
}:
buildNpmPackage (finalAttrs: {
  pname = "opengym-mcp";
  inherit version;

  __structuredAttrs = true;

  src = src;

  sourceRoot = "${finalAttrs.src.name}/mcp";

  npmDepsHash = "sha256-CjJiFKjBfXQMzi4qBnALV9mqG3G4GnUJLImWev6qiWA=";

  nativeBuildInputs = [ makeWrapper ];

  dontNpmBuild = true;

  installPhase = ''
    mkdir -p $out/lib/opengym-mcp $out/bin
    cp -r . $out/lib/opengym-mcp/

    # The tools run the app's own training helpers (frontend/src/lib) and the one
    # api module they reach (the streak rules) — the same layout mcp/Dockerfile
    # uses, with each root beside its package.json so node reads the files as the
    # ES modules they are. Without this the server dies at startup with
    # ERR_MODULE_NOT_FOUND on ../../frontend/src/lib/*.
    mkdir -p $out/lib/frontend/src $out/lib/api/coach
    cp -r ../frontend/package.json $out/lib/frontend/
    cp -r ../frontend/src/lib $out/lib/frontend/src/
    cp -r ../api/package.json $out/lib/api/
    cp -r ../api/coach/core $out/lib/api/coach/

    makeWrapper ${nodejs_26}/bin/node $out/bin/opengym-mcp \
      --add-flags "$out/lib/opengym-mcp/src/index.js" \
      --set NODE_ENV production
  '';

  meta = {
    description = "openGym MCP server — read-only stdio bridge for LLM clients";
    homepage = "https://gitlab.com/DuarteSantos8/opengym";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ gerrydoro ];
    platforms = lib.platforms.linux;
  };
})
