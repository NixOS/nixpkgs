{
  lib,
  stdenv,
  fetchFromGitHub,
  nodejs_24,
  pnpm_11,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpmBuildHook,
  python3,
  makeWrapper,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "deemix";
  version = "5.0.2";

  src = fetchFromGitHub {
    owner = "bambanah";
    repo = "deemix";
    rev = "2d87f69e2daedf24ba4b48a54c82cd789da4f84a";
    hash = "sha256-H0LG+rJiro/Uaqu0sMUTVLNQtRkxWIPiSPJzTHW6LGo=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    fetcherVersion = 4;
    hash = "sha256-yh84L5EZN/6aFdMFoc0owo8obRVO3XuU9s5dfWQEHaA=";
  };

  nativeBuildInputs = [
    nodejs_24
    pnpm_11
    pnpmConfigHook
    pnpmBuildHook
    python3
    makeWrapper
  ];

  preBuild = ''
    patchShebangs node_modules packages/*/node_modules
    # package.json pins a newer pnpm than nixpkgs ships, so every pnpm invocation
    # would try to download that version from the registry, which the sandbox has
    # no network for. This has to go in pnpm-workspace.yaml: pnpm 11 reads its
    # settings from there rather than .npmrc, and turbo does not forward
    # undeclared env vars to the task processes that run the per-package builds.
    echo 'pmOnFail: ignore' >> pnpm-workspace.yaml
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/deemix
    cp -r . $out/share/deemix/

    makeWrapper ${nodejs_24}/bin/node $out/bin/deemix-webui \
      --add-flags $out/share/deemix/packages/webui/dist/main.js \
      --set NODE_ENV production

    makeWrapper ${nodejs_24}/bin/node $out/bin/deemix-cli \
      --add-flags $out/share/deemix/packages/cli/dist/main.cjs

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Deezer downloader (webui server and cli)";
    homepage = "https://github.com/bambanah/deemix";
    license = lib.licenses.gpl3Only;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [ nimakalantar ];
    platforms = lib.platforms.unix;
    mainProgram = "deemix-cli";
  };
})
