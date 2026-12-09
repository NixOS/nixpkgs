{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  nodejs,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  ffmpeg,
  makeWrapper,
  nixosTests,
}:
let
  pnpm = pnpm_12;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "bookorbit";
  version = "3.13.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "bookorbit";
    repo = "bookorbit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FTniqwipCsim+AF0cT5dPvKsUFPldui66FW6X4Oh1S0=";
  };

  pnpmWorkspaces = [
    "client..."
    "server..."
    "@bookorbit/read-aloud-worker"
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    inherit pnpm;
    fetcherVersion = 4;
    hash = "sha256-5J3axHZsGDFgnaJ31Nw50bW/byM92DkUZOGdkd6nAIM=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmConfigHook
    ffmpeg
    makeWrapper
  ];

  buildPhase = ''
    runHook preBuild

    # ora's spinner hangs in the non-TTY sandbox without CI set.
    export CI=1

    pnpm --filter @bookorbit/types build
    pnpm --filter client run build-only
    pnpm --filter server run build

    export ONNXRUNTIME_NODE_INSTALL="skip"
    pnpm --filter @bookorbit/read-aloud-worker build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib

    pnpm --filter server \
         --config.inject-workspace-packages=true \
         --prod \
         deploy $out/lib/bookorbit

    cp -r client/dist $out/lib/bookorbit/public
    cp -r server/src/db/migrations $out/lib/bookorbit/migrations
    cp -r koreader-plugin $out/lib/bookorbit/koreader-plugin

    makeWrapper ${nodejs}/bin/node $out/bin/bookorbit \
      --run "cd $out/lib/bookorbit" \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      --set NODE_ENV production \
      --set APP_VERSION ${finalAttrs.version} \
      --add-flags "$out/lib/bookorbit/dist/main.js"

    makeWrapper ${nodejs}/bin/node $out/bin/bookorbit-migrate \
      --set NODE_ENV production \
      --add-flags "$out/lib/bookorbit/dist/scripts/migrate.js"


    pnpm --filter @bookorbit/read-aloud-worker \
         --config.inject-workspace-packages=true \
         --prod \
         deploy $out/lib/bookorbit-read-aloud-worker

    makeWrapper ${nodejs}/bin/node $out/bin/bookorbit-read-aloud-worker \
      --run "cd $out/lib/bookorbit-read-aloud-worker" \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]} \
      --set NODE_ENV production \
      --add-flags "$out/lib/bookorbit-read-aloud-worker/dist/main.js"

    runHook postInstall
  '';
  postInstall = ''
    rm -rf "$out/lib/bookorbit-read-aloud-worker/node_modules/onnxruntime-node/bin/napi-v6/win32"
    rm -rf ${
      lib.concatStringsSep " " (
        (lib.optional (
          !stdenv.hostPlatform.isx86_64
        ) "$out/lib/bookorbit-read-aloud-worker/node_modules/onnxruntime-node/bin/napi-v6/*/x64")
        ++ (lib.optional (
          !stdenv.hostPlatform.isAarch64
        ) "$out/lib/bookorbit-read-aloud-worker/node_modules/onnxruntime-node/bin/napi-v6/*/arm64")
        ++ (lib.optional (
          !stdenv.hostPlatform.isDarwin
        ) "$out/lib/bookorbit-read-aloud-worker/node_modules/onnxruntime-node/bin/napi-v6/darwin")
        ++ (lib.optional (
          !stdenv.hostPlatform.isLinux
        ) "$out/lib/bookorbit-read-aloud-worker/node_modules/onnxruntime-node/bin/napi-v6/linux")
      )
    }
  '';

  passthru = {
    tests = {
      inherit (nixosTests) bookorbit;
    };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "BookOrbit, self-hosted library management and reading platform for ebooks, PDFs, audiobooks, and comics.";
    homepage = "https://github.com/bookorbit/bookorbit";
    changelog = "https://github.com/bookorbit/bookorbit/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ iv-nn ];
    mainProgram = "bookorbit";
    platforms = lib.platforms.all;
    knownVulnerabilities = [ "CVE-2026-160865" ];
  };
})
