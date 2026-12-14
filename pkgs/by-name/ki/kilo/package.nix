{
  lib,
  stdenvNoCC,
  bubblewrap,
  bun,
  fetchFromGitHub,
  installShellFiles,
  makeBinaryWrapper,
  models-dev,
  nix-update-script,
  nodejs,
  ripgrep,
  sysctl,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "kilo";
  version = "7.8.40";

  src = fetchFromGitHub {
    owner = "Kilo-Org";
    repo = "kilocode";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qEnWdW77ZzZy/2O2R/bFQNKAuSN6j73zC7/Buq2PmqE=";
  };

  node_modules = stdenvNoCC.mkDerivation {
    pname = "${finalAttrs.pname}-node_modules";
    inherit (finalAttrs) version src;

    impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [
      "GIT_PROXY_COMMAND"
      "SOCKS_SERVER"
    ];

    nativeBuildInputs = [
      bun
      writableTmpDirAsHomeHook
    ];

    dontConfigure = true;

    buildPhase = ''
      runHook preBuild

      export BUN_INSTALL_CACHE_DIR=$(mktemp -d)
      bun install \
        --cpu="${if stdenvNoCC.hostPlatform.isAarch64 then "arm64" else "x64"}" \
        --filter './' \
        --filter './packages/opencode' \
        --filter './packages/kilo-console' \
        --frozen-lockfile \
        --ignore-scripts \
        --no-progress \
        --os="${if stdenvNoCC.hostPlatform.isLinux then "linux" else "darwin"}"

      bun --bun ./nix/scripts/canonicalize-node-modules.ts
      bun --bun ./nix/scripts/normalize-bun-binaries.ts

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      find . -type d -name node_modules -exec cp -R --parents {} $out \;

      runHook postInstall
    '';

    dontFixup = true;

    outputHash =
      {
        x86_64-linux = "sha256-hv/Rp3MI3qOedIc2sz1V6FjrO/74KZjmMPB4+EQyENE=";
        aarch64-linux = "sha256-HFJXDhec+RA93+8rRFUXg79+OlIgWoUSRHGCcGIdHm8=";
        aarch64-darwin = "sha256-UwpiZIGfxph83/01fZKIGFunilx8KpbfiKdAWS1QFmI=";
      }
      .${stdenvNoCC.hostPlatform.system}
        or (throw "unsupported system ${stdenvNoCC.hostPlatform.system}");
    outputHashAlgo = "sha256";
    outputHashMode = "recursive";
  };

  nativeBuildInputs = [
    bun
    installShellFiles
    makeBinaryWrapper
    models-dev
    nodejs
    writableTmpDirAsHomeHook
  ];

  strictDeps = true;
  __structuredAttrs = true;

  postPatch = ''
    # NOTE: Relax Bun version check to be a warning instead of an error.
    substituteInPlace packages/script/src/index.ts \
      --replace-fail 'throw new Error(`This script requires bun@''${expectedBunVersionRange}' \
                     'console.warn(`Warning: This script requires bun@''${expectedBunVersionRange}'
    substituteInPlace packages/opencode/script/build.ts \
      --replace-fail 'await $`patchelf --set-interpreter ''${interpreter} dist/''${name}/bin/kilo`' \
                     'await $`true`'

    # Skip pinned Bun version check. May need to be changed if https://github.com/Kilo-Org/kilocode/pull/16539 gets merged.
    substituteInPlace packages/opencode/script/build.ts \
      --replace-warn 'if (Bun.revision !== KiloBun.pin.revision) {' \
                     'if (false) {'
  '';

  configurePhase = ''
    runHook preConfigure

    cp -R ${finalAttrs.node_modules}/. .
    patchShebangs node_modules
    patchShebangs packages/*/node_modules

    runHook postConfigure
  '';

  env.KILO_CHANNEL = "latest";
  env.KILO_VERSION = finalAttrs.version;
  env.KILO_SKIP_BUNDLED_BWRAP = "1";
  env.MODELS_DEV_API_JSON = "${models-dev}/dist/_api.json";

  buildPhase = ''
    runHook preBuild

    cd ./packages/opencode
    bun --bun ./script/build.ts --single --skip-install --skip-embed-web-ui
    bun --bun ./script/schema.ts config.json tui.json

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 dist/@kilocode/cli-*/bin/kilo $out/bin/kilo
    ln -s kilo $out/bin/kilocode

    wrapProgram $out/bin/kilo \
      ${lib.optionalString stdenvNoCC.hostPlatform.isLinux "--set KILO_BWRAP_PATH ${bubblewrap}/bin/bwrap"} \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            ripgrep
          ]
          ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [
            sysctl
          ]
        )
      }

    install -Dm644 config.json $out/share/kilocode/config.json
    install -Dm644 tui.json $out/share/kilocode/tui.json

    runHook postInstall
  '';

  postInstall = lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    installShellCompletion --cmd kilo \
      --bash <($out/bin/kilo completion) \
      --zsh <(SHELL=/bin/zsh $out/bin/kilo completion)
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  doInstallCheck = true;
  versionCheckKeepEnvironment = [
    "HOME"
    "KILO_CHANNEL"
    "KILO_VERSION"
    "MODELS_DEV_API_JSON"
  ];
  versionCheckProgram = "${placeholder "out"}/bin/kilo";
  versionCheckProgramArg = "--version";

  passthru = {
    jsonschema = {
      config = "${placeholder "out"}/share/kilocode/config.json";
      tui = "${placeholder "out"}/share/kilocode/tui.json";
    };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "node_modules"
      ];
    };
  };

  meta = {
    description = "Terminal User Interface for Kilo Code";
    homepage = "https://github.com/Kilo-Org/kilocode";
    changelog = "https://github.com/Kilo-Org/kilocode/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://www.npmjs.com/package/@kilocode/cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      xiaoxiangmoe
    ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "kilo";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
      "aarch64-darwin"
    ];
  };
})
