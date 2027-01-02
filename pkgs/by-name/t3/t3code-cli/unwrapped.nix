{
  autoPatchelfHook,
  fetchFromGitHub,
  installShellFiles,
  lib,
  makeBinaryWrapper,
  nix-update-script,
  nodejs_26,
  stdenv,
  vulkan-loader,
  fetchPnpmDeps,
  pnpm_12,
  pnpmConfigHook,
}:

stdenv.mkDerivation (
  finalAttrs:
  let
    nodeArch = stdenv.hostPlatform.node.arch;
    nodePlatform = stdenv.hostPlatform.node.platform;
    # Upstream package.json requires Node.js 26; the nixpkgs default is still 24.
    nodejs = nodejs_26;
    pnpm = pnpm_12;
  in
  {
    pname = "t3code-cli-unwrapped";
    version = "0.1.17";
    strictDeps = true;
    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "pingdotgg";
      repo = "t3code";
      tag = "v${finalAttrs.version}";
      hash = "sha256-S9Rq49GulW3bryT66IfT1wvAtw5zswnT8JvfPwgxazM=";
    };

    patches = lib.optional stdenv.hostPlatform.isLinux ./use-system-browser.patch;

    postPatch = ''
      # The public identifiers are baked into the web client at build time.
      cp .env.example .env
    '';

    nativeBuildInputs = [
      installShellFiles
      makeBinaryWrapper
      nodejs
      pnpmConfigHook
      pnpm
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

    buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
      stdenv.cc.cc.lib
      vulkan-loader
    ];

    pnpmWorkspaces = [
      # `...` suffix is used to also include other workspace packages that are
      # directly or indirectly depended on by the listed packages, such as
      # `@t3tools/contracts` and `@t3tools/shared`.
      "@t3tools/monorepo"
      "t3..."
      # The web UI generates license notices for the desktop app too.
      "@t3tools/desktop..."
      "@t3tools/scripts..."
    ];

    # pnpm <12.20 misses the undici catalog override in frozen installs.
    prePnpmInstall = ''
      substituteInPlace apps/server/package.json \
        --replace-fail '"undici": "catalog:"' '"undici": "8.12.4"'
    '';

    pnpmDeps = fetchPnpmDeps {
      inherit pnpm;
      inherit (finalAttrs)
        version
        src
        pnpmWorkspaces
        prePnpmInstall
        ;

      # Both builds use the same offline store.
      pname = "t3code-unwrapped";
      fetcherVersion = 5;
      hash = "sha256-/OnlJ15FHNm53qjSpTW5l8007olKp5cAuJ18dk6VAzI=";
    };

    # Don't let pnpm reinstall dependencies after the version update.
    env.pnpm_config_verify_deps_before_run = "false";

    preBuild = ''
      node scripts/update-release-package-versions.ts ${finalAttrs.version}

      # pnpmConfigHook only patches root node_modules. Workspace shims must also
      # use Nix's shell: macOS /bin/sh breaks pnpm's sandbox helper lookup.
      patchShebangs apps/*/node_modules packages/*/node_modules scripts/node_modules
    '';

    buildPhase = ''
      runHook preBuild
      pnpm exec vp run --filter t3 build
      runHook postBuild
    '';

    # Some npm packages ship musl and glibc binaries together.
    autoPatchelfIgnoreMissingDeps = [ "libc.musl-*.so.*" ];

    # Speech backends load sibling libraries relative to their own directory.
    autoPatchelfFlags = [ "--preserve-origin" ];

    installPhase = ''
      runHook preInstall

      # Reinstall runtime dependencies because --prod leaves previously installed
      # build tools in node_modules/.pnpm.
      rm -rf node_modules apps/{server,desktop}/node_modules
      pnpm install --offline --prod --ignore-scripts --frozen-lockfile \
        --filter t3

      # Keep only the native binaries for this platform.
      rm -rf apps/server/node_modules/node-pty/third_party/conpty
      find node_modules -type d -path '*/prebuilds/*' \
        ! -path '*/prebuilds/${nodePlatform}-${nodeArch}*' -prune -exec rm -r {} +
      find apps/server/node_modules/onnxruntime-node/bin/napi-v6 -mindepth 2 -maxdepth 2 \
        ! -path '*/${nodePlatform}/${nodeArch}' -exec rm -r {} +

      mkdir -p "$out/libexec/t3code"
      cp -r --parents \
        node_modules apps/server/{node_modules,dist} \
        "$out/libexec/t3code"

      # Drop dangling workspace links and exclude source maps like upstream.
      find "$out/libexec/t3code" \( -xtype l -o -name '*.map' \) -delete

      makeWrapper ${lib.getExe nodejs} "$out"/bin/t3 \
        --add-flags "$out"/libexec/t3code/apps/server/dist/bin.mjs
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # ONNX ships a second copy under the full version number.
      onnx="$out/libexec/t3code/apps/server/node_modules/onnxruntime-node/bin/napi-v6/darwin/${nodeArch}"
      if [[ -f "$onnx/libonnxruntime.1.dylib" && ! -L "$onnx/libonnxruntime.1.dylib" ]]; then
        rm -f "$onnx"/libonnxruntime.1.*.*.dylib
      fi
    ''
    + ''
      runHook postInstall
    '';

    postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      for shell in bash fish zsh; do
        installShellCompletion --cmd t3 --"$shell" <("$out/bin/t3" --completions "$shell")
      done
    '';

    preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
      # Load Vulkan with Koffi so Read Aloud's downloaded plugin can find it.
      patchelf --add-needed libvulkan.so.1 \
        "$out/libexec/t3code/node_modules/.pnpm/node_modules/@koromix/koffi-linux-${nodeArch}/linux_${nodeArch}/koffi.node"
    '';

    doInstallCheck = stdenv.hostPlatform.isLinux && stdenv.buildPlatform.canExecute stdenv.hostPlatform;
    installCheckPhase = ''
      runHook preInstallCheck

      cd "$out/libexec/t3code/apps/server"
      node --input-type=module -e '
        import "onnxruntime-node";
        import { getAvailableBackends } from "transcribe-cpp";
        if (!getAvailableBackends().some(backend => backend.kind === "cpu")) {
          throw new Error("Native speech CPU backend is unavailable");
        }
      '

      runHook postInstallCheck
    '';

    passthru = {
      inherit nodejs pnpm;
      updateScript = nix-update-script {
        attrPath = "t3code-cli.unwrapped";
        extraArgs = [ "--use-github-releases" ];
      };
    };

    meta = {
      description = "Command-line interface and web UI for T3 Code";
      homepage = "https://t3.codes";
      downloadPage = "https://t3.codes/download";
      changelog = "https://github.com/pingdotgg/t3code/releases/tag/${finalAttrs.src.tag}";
      license = lib.licenses.mit;
      sourceProvenance = with lib.sourceTypes; [
        fromSource
        binaryNativeCode # Native Node.js modules
        binaryBytecode # WebAssembly
      ];
      maintainers = with lib.maintainers; [
        _0x4bs3nt
        iamanaws
        qweered
      ];
      mainProgram = "t3";
      inherit (nodejs.meta) platforms;
    };
  }
)
