{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  jq,
  coreutils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "opencode-browse";
  version = "0.4.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "anomalyco";
    repo = "browse";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Jo+bZHBcBQsBGRzvGEZblc01Ywm+k5nKvKr2KdoQa08=";
  };

  sourceRoot = "${finalAttrs.src.name}/rust";
  cargoHash = "sha256-YNt+tMgSGua4dGsxd6gpw/jK5HfEtQdLgS/rhBx/wQA=";

  # The integration suites launch real browsers and exercise self-updates.
  checkType = "debug";
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];
  preCheck = ''
    # The Linux relay test distinguishes true from false by inode. Both link
    # to the same multicall executable in nixpkgs.
    mkdir -p "$TMPDIR/test-bin"
    cp "$(type -P true)" "$TMPDIR/test-bin/true"
    export PATH="$TMPDIR/test-bin:$PATH"
  '';

  nativeBuildInputs = [ makeBinaryWrapper ];
  nativeInstallCheckInputs = [
    coreutils
    jq
  ];

  # Nix owns updates; do not let the upstream updater replace this binary.
  postFixup = ''
    wrapProgram "$out/bin/browse" --set OPENCODE_BROWSER_AUTO_UPDATE off
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    test "$("$out/bin/browse" --version)" = "${finalAttrs.version}"
    status=0
    printf '%s\n' '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"nixpkgs","version":"1"}}}' \
      | timeout 15 "$out/bin/browse" mcp > "$TMPDIR/initialize.json" || status=$?
    test "$status" -eq 0 || test "$status" -eq 130
    jq -se 'any(.[]; .id == 1 and .result.serverInfo.name == "browse" and .result.serverInfo.version == "${finalAttrs.version}")' \
      "$TMPDIR/initialize.json"
    runHook postInstallCheck
  '';

  meta = {
    description = "MCP server and CLI for automating a signed-in Chromium browser";
    homepage = "https://github.com/anomalyco/browse";
    changelog = "https://github.com/anomalyco/browse/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ repparw ];
    mainProgram = "browse";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
