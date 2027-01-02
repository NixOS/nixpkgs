{
  lib,
  stdenvNoCC,
  knotless,
  makeBinaryWrapper,
  nodejs,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "knotless-claude-review";
  inherit (knotless) version src;

  nativeBuildInputs = [
    makeBinaryWrapper
  ];

  buildInputs = [
    nodejs
  ];

  dontConfigure = true;
  dontBuild = true;

  # As upstream's deploy/build-client.sh ships it, with the knotless-mcp
  # it reads pulls through from the same release
  installPhase = ''
    runHook preInstall

    install -Dm755 crates/knotless-agent/claude-review $out/libexec/knotless-claude-review
    patchShebangs --host $out/libexec/knotless-claude-review
    makeWrapper $out/libexec/knotless-claude-review $out/bin/knotless-claude-review \
      --set-default KNOTLESS_MCP ${lib.getExe' knotless "knotless-mcp"}

    runHook postInstall
  '';

  __structuredAttrs = true;
  strictDeps = true;

  meta = {
    description = "Review knotless pulls with Claude Code, for knotless-agent";
    longDescription = ''
      The command `knotless-agent review --command knotless-claude-review`
      runs to review a pull with Claude Code. It needs `claude` on PATH, or
      named by the CLAUDE environment variable.
    '';
    inherit (knotless.meta) homepage changelog license;
    maintainers = [ lib.maintainers.esteve ];
    mainProgram = "knotless-claude-review";
  };
})
