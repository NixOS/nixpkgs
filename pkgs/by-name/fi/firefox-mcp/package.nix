{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  geckodriver,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "firefox-mcp";
  version = "0.11.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "firefox-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-47ZWiY9mB+KhP2gpR94yHrey/zm0boXwbN+wuxHtdds=";
  };

  npmDepsHash = "sha256-eEsatjsovS77l00qdDsW/SmL0+MDEBE5dA0PoqsHTvE=";

  nativeBuildInputs = [ makeWrapper ];

  # The `geckodriver` npm dependency's install script downloads a prebuilt binary from the network,
  # which is unavailable in the sandbox. The server locates geckodriver on PATH first (see
  # src/firefox/core.ts), so skip the install scripts and provide geckodriver from nixpkgs via the
  # wrapper below.
  npmFlags = [ "--ignore-scripts" ];

  # `npm run build` (tsup) emits dist/index.js, the package's bin entry point.
  postInstall = ''
    wrapProgram $out/bin/firefox-mcp \
      --prefix PATH : ${lib.makeBinPath [ geckodriver ]}
    ln -s firefox-mcp $out/bin/firefox-devtools-mcp
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Model Context Protocol server for Firefox DevTools automation";
    longDescription = ''
      A Model Context Protocol (MCP) server that automates Firefox via WebDriver BiDi.
      It works with MCP clients such as Claude Code, Claude Desktop, Cursor and Cline,
      exposing tools to navigate pages, take snapshots, inspect the DOM, capture network requests
      and console messages, take screenshots and more.

      Firefox 153 or later is required at runtime.
    '';
    homepage = "https://github.com/mozilla/firefox-mcp";
    changelog = "https://github.com/mozilla/firefox-mcp/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ philiptaron ];
    mainProgram = "firefox-mcp";
    platforms = lib.platforms.unix;
  };
})
