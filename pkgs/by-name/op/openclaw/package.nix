{
  lib,
  stdenvNoCC,
  buildPackages,
  fetchFromGitHub,
  fetchurl,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  nodejs-slim_24,
  makeWrapper,
  versionCheckHook,
  rolldown,
  installShellFiles,
  version ? "2026.12.17",
}:
let
  pnpm = pnpm_11.override { nodejs-slim = nodejs-slim_24; };

  # The worker-deploy build step embeds the darwin fs-safe native addons and
  # downloads them from the npm registry unless they are already in
  # .artifacts/worker-native-assets. Pre-seed that cache so the build stays
  # offline. Version and integrity must match the `@openclaw/fs-safe-darwin-*`
  # entries pinned by the root `@openclaw/fs-safe` in pnpm-lock.yaml.
  fsSafeNativeVersion = "0.28.2";
  fsSafeNativeArchives = {
    "darwin-arm64" =
      "sha512-cixGTQu9nZkX1AdnII4MZzoywINyH7/BG9Pix0AJoE22U7lak3VVEeGKrJ7G9/8Os3SYSvtzk6eipVqNcX087Q==";
    "darwin-x64" =
      "sha512-+eGmrPB0xysts7HrPDi62Fu6gi69uNLNhJLYOXl/iJQxE2U9ubZWixSaY5bjlXjVSTGQii3qUU7+iDaKPIARVw==";
  };
  seedFsSafeNativeArchives = lib.concatStrings (
    lib.mapAttrsToList (
      target: integrity:
      let
        archive = fetchurl {
          url = "https://registry.npmjs.org/@openclaw/fs-safe-${target}/-/fs-safe-${target}-${fsSafeNativeVersion}.tgz";
          hash = integrity;
        };
      in
      ''
        digest=$(printf '%s' ${lib.escapeShellArg integrity} | sha256sum | cut -d' ' -f1)
        cp ${archive} .artifacts/worker-native-assets/${target}-${fsSafeNativeVersion}-$digest.tgz
      ''
    ) fsSafeNativeArchives
  );
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openclaw";
  version = version;

  src = fetchFromGitHub {
    owner = "openclaw";
    repo = "openclaw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HEMhlf81qf1kRdKLrQV4xfETHe/QYNwO+yrNv7bXzbc=";
  };

  pnpmDepsHash = "sha256-wOsBXvH7iIDm6/ONdRCu66GL8sUdRPfm5W/nIsgTq8Y=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 4;
    # Fetch-only: hardlink instead of upstream's clone-or-copy, which copies every
    # platform's packages and needs >18G of scratch space. Store output is unchanged.
    pnpmInstallFlags = [ "--package-import-method=hardlink" ];
    hash = finalAttrs.pnpmDepsHash;
  };

  buildInputs = [ rolldown ];

  # The build refuses to pick a heap size when it cannot see a cgroup memory
  # limit, which is the case in the Nix sandbox.
  env.OPENCLAW_TSDOWN_MAX_OLD_SPACE_MB = "8192";

  nativeBuildInputs = [
    pnpmConfigHook
    pnpm
    nodejs-slim_24
    makeWrapper
    installShellFiles
  ];

  buildPhase = ''
    runHook preBuild

    pnpm install --frozen-lockfile

    # Replace pnpm-installed rolldown with the Nix-built version
    rm -rf node_modules/rolldown node_modules/@rolldown/pluginutils
    mkdir -p node_modules/@rolldown node_modules/.pnpm/node_modules/@rolldown
    cp -r ${rolldown}/lib/node_modules/rolldown node_modules/rolldown
    cp -r ${rolldown}/lib/node_modules/@rolldown/pluginutils node_modules/@rolldown/pluginutils
    cp -r ${rolldown}/lib/node_modules/rolldown node_modules/.pnpm/node_modules/rolldown
    cp -r ${rolldown}/lib/node_modules/@rolldown/pluginutils node_modules/.pnpm/node_modules/@rolldown/pluginutils
    chmod -R u+w node_modules/rolldown node_modules/@rolldown/pluginutils \
      node_modules/.pnpm/node_modules/rolldown node_modules/.pnpm/node_modules/@rolldown/pluginutils

    mkdir -p .artifacts/worker-native-assets
    ${seedFsSafeNativeArchives}

    pnpm build
    pnpm ui:build

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    libdir=$out/lib/openclaw
    mkdir -p $libdir $out/bin


    cp --reflink=auto -r package.json dist node_modules $libdir/
    cp --reflink=auto -r docs skills patches extensions packages qa $libdir/
    mkdir -p $libdir/src
    cp --reflink=auto -r src/agents $libdir/src/

    rm -f $libdir/node_modules/.pnpm/node_modules/clawdbot \
      $libdir/node_modules/.pnpm/node_modules/moltbot \
      $libdir/node_modules/.pnpm/node_modules/@openclaw/solid-lint \
      $libdir/node_modules/.pnpm/node_modules/openclaw-inline-incident-example \
      $libdir/node_modules/.pnpm/node_modules/openclaw-control-ui \
      $libdir/node_modules/.pnpm/node_modules/@openclaw/example-ai-chat

    # Remove broken symlinks created by pnpm workspace linking in extensions
    find $libdir/extensions $libdir/packages -xtype l -delete
    # Remove symlinks pointing back to the build sandbox
    find $libdir/dist/extensions -type l -lname "$NIX_BUILD_TOP/*" -delete

    makeWrapper ${lib.getExe nodejs-slim_24} $out/bin/openclaw \
      --add-flags "$libdir/dist/index.js" \
      --set NODE_PATH "$libdir/node_modules"
    ln -s $out/bin/openclaw $out/bin/moltbot
    ln -s $out/bin/openclaw $out/bin/clawdbot

    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenvNoCC.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenvNoCC.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd openclaw \
        --bash <(${emulator} $out/bin/openclaw completion --shell bash) \
        --fish <(${emulator} $out/bin/openclaw completion --shell fish) \
        --zsh  <(${emulator} $out/bin/openclaw completion --shell zsh)
    ''
  );

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Self-hosted, open-source AI assistant/agent";
    longDescription = ''
      Self-hosted AI assistant/agent connected to all your apps on your Linux
      or macOS machine and controlled via your choice of chat app.

      Note: Project is in early/rapid development and uses LLMs to parse untrusted
      content while having full access to system by default.

      Parsing untrusted input with LLMs leaves them vulnerable to prompt injection.

      (Originally known as Moltbot and ClawdBot)
    '';
    homepage = "https://openclaw.ai";
    changelog = "https://github.com/openclaw/openclaw/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "openclaw";
    maintainers = with lib.maintainers; [
      chrisportela
      mkg20001
      nikhilmaddirala
    ];
    platforms = with lib.platforms; linux ++ darwin;
    knownVulnerabilities = [
      "Project uses LLMs to parse untrusted content, making it vulnerable to prompt injection, while having full access to system by default."
    ];
  };
})
