{
  autoPatchelfHook,
  callPackage,
  cctools,
  copyDesktopItems,
  electron_44,
  fetchFromGitHub,
  installShellFiles,
  jq,
  lib,
  libicns,
  libsecret,
  libxkbcommon,
  makeBinaryWrapper,
  makeDesktopItem,
  nix-update-script,
  nodejs_26,
  pkg-config,
  stdenv,
  swift,
  vulkan-loader,
  writeDarwinBundle,
  xcbuild,
  fetchPnpmDeps,
  pnpm_12,
  pnpmConfigHook,
  pnpmBuildHook,
}:

stdenv.mkDerivation (
  finalAttrs:
  let
    appName = "T3 Code (Beta)";
    nodeArch = stdenv.hostPlatform.node.arch;
    nodePlatform = stdenv.hostPlatform.node.platform;
    electron = electron_44;
    # Upstream package.json requires Node.js 26; the nixpkgs default is still 24.
    nodejs = nodejs_26;
    pnpm = pnpm_12;
    captureHelpers = lib.genAttrs [ "kde" "hyprland" ] (
      backend:
      callPackage ./capture-helper.nix {
        inherit backend;
        inherit (finalAttrs) src version;
      }
    );
    desktopIcon =
      if stdenv.hostPlatform.isDarwin then
        "assets/prod/black-macos-1024.png"
      else
        "assets/prod/black-universal-1024.png";

  in
  {
    pname = "t3code-unwrapped";
    version = "0.1.17";
    strictDeps = true;
    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "pingdotgg";
      repo = "t3code";
      tag = "v${finalAttrs.version}";
      hash = "sha256-S9Rq49GulW3bryT66IfT1wvAtw5zswnT8JvfPwgxazM=";
    };

    postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
      substituteInPlace apps/server/src/preview/PreviewBrowser.ts \
        --replace-fail 'const executable = path.join(installRoot, release.version, executableName);' \
                       'const executable = process.env.T3CODE_BROWSER_PATH || path.join(installRoot, release.version, executableName);'

      substituteInPlace apps/server/src/preview/PreviewBrowserHost.ts \
        --replace-fail 'export const APPARMOR_PROFILE_PATH = "/etc/apparmor.d/t3-chrome-headless-shell";' \
                       'const nixBrowserAppArmorPath = process.env.T3CODE_BROWSER_APPARMOR_PATH;
      const nixBrowserProfileName = nixBrowserAppArmorPath ? `t3-nix-''${nixBrowserAppArmorPath.split("/")[3]}` : "t3-chrome-headless-shell";
      export const APPARMOR_PROFILE_PATH = `/etc/apparmor.d/''${nixBrowserProfileName}`;' \
        --replace-fail 'profile t3-chrome-headless-shell /**/tools/chrome-headless-shell/*/*/chrome-headless-shell flags=(unconfined) {' \
                       'profile ''${nixBrowserProfileName} ''${nixBrowserAppArmorPath ?? "/**/tools/chrome-headless-shell/*/*/chrome-headless-shell"} flags=(unconfined) {' \
        --replace-fail 'include if exists <local/t3-chrome-headless-shell>' \
                       'include if exists <local/''${nixBrowserProfileName}>'

      substituteInPlace apps/server/src/cli/browser.ts \
        --replace-fail 'const browser = yield* installedBrowser(baseDirPath);' \
                       'const browser = env.T3CODE_BROWSER_PATH ? Option.some(env.T3CODE_BROWSER_PATH) : yield* installedBrowser(baseDirPath);'
    '';

    nativeBuildInputs = [
      installShellFiles
      jq
      makeBinaryWrapper
      nodejs
      pnpmConfigHook
      pnpmBuildHook
      pnpm
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      autoPatchelfHook
      copyDesktopItems
      pkg-config
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      cctools.libtool
      libicns
      swift
      writeDarwinBundle
      xcbuild
    ];

    buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
      libsecret
      libxkbcommon
      stdenv.cc.cc.lib
      vulkan-loader
    ];

    pnpmWorkspaces = [
      # `...` suffix is used to also include other workspace packages that are
      # directly or indirectly depended on by the listed packages, such as
      # `@t3tools/contracts` and `@t3tools/shared`.
      "@t3tools/monorepo"
      "t3..."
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
        pname
        version
        src
        pnpmWorkspaces
        prePnpmInstall
        ;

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

    pnpmBuildScript = "build:desktop";

    # Some npm packages ship musl and glibc binaries together.
    autoPatchelfIgnoreMissingDeps = [ "libc.musl-*.so.*" ];

    # Speech backends load sibling libraries relative to their own directory.
    autoPatchelfFlags = [ "--preserve-origin" ];

    # Generate the bundle while the packaging scripts still have their dependencies.
    preInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir --parents "$out/Applications/${appName}.app/Contents/"{MacOS,Resources}
      png2icns \
        "$out/Applications/${appName}.app/Contents/Resources/t3code.icns" \
        ${desktopIcon}

      # writeDarwinBundle is a shebangless bash script; run it explicitly via
      # stdenv.shell to avoid Darwin's intermittent ENOEXEC fallback issues.
      ${stdenv.shell} ${lib.getExe writeDarwinBundle} \
        "$out" "${appName}" t3code-desktop t3code

      # Import upstream's usage descriptions without running its packaging CLI.
      pnpm --dir scripts exec node --input-type=module - \
        "$out/Applications/${appName}.app/Contents/Info.plist" <<'EOF'
      import { readFileSync, writeFileSync } from "node:fs";
      import { Effect, Path } from "effect";
      import plist from "plist";
      import { createBuildConfig } from "./build-desktop-artifact.ts";

      const config = createBuildConfig("mac", "dir", "${finalAttrs.version}", false, false);
      const { mac } = await Effect.runPromise(Effect.provide(config, Path.layer));
      const file = process.argv[2];
      const info = plist.parse(readFileSync(file, "utf8"));
      for (const [key, value] of Object.entries(mac.extendInfo)) {
        if (/^NS.*UsageDescription$/.test(key)) info[key] = value;
      }
      writeFileSync(file, plist.build(info));
      EOF
    '';

    installPhase = ''
      runHook preInstall

      # Reinstall runtime dependencies because --prod leaves previously installed
      # build tools in node_modules/.pnpm.
      rm -rf node_modules apps/{server,desktop}/node_modules
      pnpm install --offline --prod --ignore-scripts --frozen-lockfile \
        --filter t3 --filter @t3tools/desktop

      # Keep only the native binaries for this platform.
      rm -rf apps/server/node_modules/node-pty/third_party/conpty
      find node_modules -type d -path '*/prebuilds/*' \
        ! -path '*/prebuilds/${nodePlatform}-${nodeArch}*' -prune -exec rm -r {} +
      find apps/server/node_modules/onnxruntime-node/bin/napi-v6 -mindepth 2 -maxdepth 2 \
        ! -path '*/${nodePlatform}/${nodeArch}' -exec rm -r {} +

      mkdir -p "$out/libexec/t3code"
      cp -r --parents \
        node_modules apps/server/{node_modules,dist} apps/desktop/{node_modules,dist-electron} \
        "$out/libexec/t3code"

      # Electron derives the app name, and with it the safeStorage keyring /
      # Keychain identity, from `productName` or `name`. Use `t3code` like the
      # official builds so encrypted data stays readable across rebrands.
      jq '.name = "t3code" | del(.productName)' apps/desktop/package.json \
        > "$out"/libexec/t3code/apps/desktop/package.json

      install -Dm444 ${desktopIcon} \
        "$out"/libexec/t3code/apps/desktop/prod-resources/icon.png
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm755 \
        native/browser-secret/build/${nodeArch}/t3-browser-secret \
        "$out"/libexec/t3code/apps/desktop/prod-resources/browser-secret/t3-browser-secret

      # Shared Electron uses the unpackaged resource paths in DesktopSnapShot.
      while IFS= read -r file; do
        install -Dm444 "apps/desktop/gnome-extension/$file" \
          "$out/libexec/t3code/apps/desktop/gnome-extension/$file"
      done < <(jq -r '.files[]' apps/desktop/gnome-extension/bundle.json)

      # The setup code rejects symlinks, including for bundled helpers.
      install -Dm755 ${lib.getExe captureHelpers.kde} \
        "$out/libexec/t3code/native/kde-snap-shot/target/release/t3-kde-snap-shot"
      install -Dm755 ${lib.getExe captureHelpers.hyprland} \
        "$out/libexec/t3code/native/hyprland-snap-shot/target/release/t3-hyprland-snap-shot"
      cp -r ${captureHelpers.hyprland}/share/t3code/hyprland-capture/protocols \
        "$out/libexec/t3code/native/hyprland-snap-shot/"
    ''
    + ''

      # Drop dangling workspace links and exclude source maps like upstream.
      find "$out/libexec/t3code" \( -xtype l -o -name '*.map' \) -delete

      makeWrapper ${lib.getExe nodejs} "$out"/bin/t3 \
        --add-flags "$out"/libexec/t3code/apps/server/dist/bin.mjs

      makeWrapper ${lib.getExe electron} "$out"/bin/t3code-desktop \
        --add-flags "$out"/libexec/t3code/apps/desktop \
        --set-default T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code-desktop" \
        --inherit-argv0
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # Shared Electron looks for the Apple Speech helper in the source tree layout.
      helper=native/apple-speech/build/${nodeArch}/t3-apple-speech
      install -Dm755 "$helper" "$out/libexec/t3code/$helper"

      # ONNX ships a second copy under the full version number.
      onnx="$out/libexec/t3code/apps/server/node_modules/onnxruntime-node/bin/napi-v6/darwin/${nodeArch}"
      if [[ -f "$onnx/libonnxruntime.1.dylib" && ! -L "$onnx/libonnxruntime.1.dylib" ]]; then
        rm -f "$onnx"/libonnxruntime.1.*.*.dylib
      fi
    ''
    + ''
      install -Dm444 ${desktopIcon} \
        "$out"/share/icons/hicolor/1024x1024/apps/t3code.png
      install -Dm444 assets/prod/logo.svg \
        "$out"/share/icons/hicolor/scalable/apps/t3code.svg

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

      # Electron can expose missing C++ dependencies that standalone Node masks.
      cd "$out/libexec/t3code/apps/server"
      ELECTRON_RUN_AS_NODE=1 ${lib.getExe electron} --input-type=module -e '
        import "onnxruntime-node";
        import { getAvailableBackends } from "transcribe-cpp";
        if (!getAvailableBackends().some(backend => backend.kind === "cpu")) {
          throw new Error("Native speech CPU backend is unavailable");
        }
      '

      runHook postInstallCheck
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "t3code";
        desktopName = appName;
        comment = "Minimal web GUI for coding agents";
        exec = "t3code-desktop %U";
        terminal = false;
        icon = "t3code";
        startupWMClass = "com.t3tools.T3Code";
        categories = [ "Development" ];
        mimeTypes = [ "x-scheme-handler/t3code" ];
      })
    ];

    passthru = {
      inherit captureHelpers;
      updateScript = nix-update-script {
        attrPath = "t3code.unwrapped";
        extraArgs = [ "--use-github-releases" ];
      };
    };

    meta = {
      description = "Minimal web GUI for coding agents";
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
      mainProgram = "t3code-desktop";
      mainDarwinApp = "${appName}.app";
      inherit (nodejs.meta) platforms;
    };
  }
)
