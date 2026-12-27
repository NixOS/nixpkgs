{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  nodejs-slim,
  esbuild,
  nix-update-script,
  runCommand,
  jq,
}:

let
  pnpm = pnpm_11;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "docker-compose-language-service";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "vscode-containers";
    tag = "microsoft-compose-language-service-v${finalAttrs.version}";
    hash = "sha256-wZB5PJARQXdSrZnGmRrgFFr/Toz9J2TyKdHgZUtA5Ug=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  pnpmWorkspaces = [ "@microsoft/compose-language-service" ];
  pnpmInstallFlags = [ "--prod" ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      pnpmInstallFlags
      ;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-4TboHfckzF+5/YKUFYnhMF6xiNmaJTrxUlQLOrkCAqs=";
  };

  nativeBuildInputs = [
    nodejs-slim
    pnpm
    pnpmConfigHook
    esbuild
  ];

  buildPhase = ''
    runHook preBuild

    esbuild packages/compose-language-service/src/server.ts \
      --bundle --platform=node \
      --banner:js='#!${lib.getExe nodejs-slim}' \
      --outfile=docker-compose-langserver

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 docker-compose-langserver $out/bin/docker-compose-langserver
    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--use-github-releases"
        # Microsoft's npm release pipeline marks GitHub releases as prereleases.
        "--version=unstable"
        "--version-regex"
        "^microsoft-compose-language-service-v([0-9]+[.][0-9]+[.][0-9]+)$"
      ];
    };

    tests.smoke = runCommand "${finalAttrs.pname}-smoke-test" { } ''
      coproc LSP { timeout 10 ${lib.getExe finalAttrs.finalPackage} --stdio; }

      request='{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"processId":null,"rootUri":null,"capabilities":{}}}'
      printf 'Content-Length: %d\r\n\r\n%s' "''${#request}" "$request" >&"''${LSP[1]}"

      # Read the Content-Length header, blank line and JSON-RPC response.
      {
        IFS=$' \r' read -r _ length
        read -r _
        read -r -N "$length" response
      } <&"''${LSP[0]}"

      ${lib.getExe jq} -e '.id == 1 and (.result.capabilities | type == "object")' <<< "$response" > "$out"
    '';
  };

  meta = {
    description = "Language service for Docker Compose documents";
    homepage = "https://github.com/microsoft/vscode-containers/tree/main/packages/compose-language-service";
    changelog = "https://github.com/microsoft/vscode-containers/blob/${finalAttrs.src.tag}/packages/compose-language-service/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dfjay
      natsukium
    ];
    mainProgram = "docker-compose-langserver";
    platforms = nodejs-slim.meta.platforms;
  };
})
