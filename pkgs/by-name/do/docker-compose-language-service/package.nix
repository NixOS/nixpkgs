{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  nodejs,
  esbuild,
  nix-update-script,
}:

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
    pnpm = pnpm_11;
    fetcherVersion = 5;
    hash = "sha256-4TboHfckzF+5/YKUFYnhMF6xiNmaJTrxUlQLOrkCAqs=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm_11
    pnpmConfigHook
    esbuild
  ];

  buildPhase = ''
    runHook preBuild

    esbuild packages/compose-language-service/src/server.ts \
      --bundle --platform=node \
      --banner:js='#!${lib.getExe nodejs}' \
      --outfile=docker-compose-langserver

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 docker-compose-langserver $out/bin/docker-compose-langserver
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      # Microsoft's npm release pipeline marks GitHub releases as prereleases.
      "--version=unstable"
      "--version-regex"
      "^microsoft-compose-language-service-v([0-9]+[.][0-9]+[.][0-9]+)$"
    ];
  };

  meta = {
    description = "Language service for Docker Compose documents";
    homepage = "https://github.com/microsoft/vscode-containers/tree/main/packages/compose-language-service";
    changelog = "https://github.com/microsoft/vscode-containers/blob/${finalAttrs.src.tag}/packages/compose-language-service/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ natsukium ];
    mainProgram = "docker-compose-langserver";
    platforms = nodejs.meta.platforms;
  };
})
