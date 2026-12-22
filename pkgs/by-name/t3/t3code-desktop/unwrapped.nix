{
  autoPatchelfHook,
  callPackage,
  cctools,
  cli,
  copyDesktopItems,
  electron_44,
  jq,
  lib,
  libicns,
  libsecret,
  libxkbcommon,
  makeBinaryWrapper,
  makeDesktopItem,
  pkg-config,
  stdenv,
  swift,
  writeDarwinBundle,
  xcbuild,
  pnpmConfigHook,
}:

stdenv.mkDerivation (
  finalAttrs:
  let
    appName = "T3 Code (Beta)";
    nodeArch = stdenv.hostPlatform.node.arch;
    electron = electron_44;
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
    pname = "t3code-desktop-unwrapped";
    inherit (cli)
      version
      src
      postPatch
      pnpmDeps
      prePnpmInstall
      preBuild
      ;
    strictDeps = true;
    __structuredAttrs = true;

    nativeBuildInputs = [
      jq
      makeBinaryWrapper
      cli.nodejs
      pnpmConfigHook
      cli.pnpm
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
    ];

    pnpmWorkspaces = [
      "@t3tools/monorepo"
      "@t3tools/desktop..."
      "@t3tools/scripts..."
    ];

    env.pnpm_config_verify_deps_before_run = "false";

    buildPhase = ''
      runHook preBuild
      # The CLI already provides the server and web UI.
      pnpm exec vp run --filter @t3tools/desktop --ignore-depends-on build
      runHook postBuild
    '';

    autoPatchelfIgnoreMissingDeps = [ "libc.musl-*.so.*" ];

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
      rm -rf node_modules apps/desktop/node_modules
      pnpm install --offline --prod --ignore-scripts --frozen-lockfile --filter @t3tools/desktop

      mkdir -p "$out/libexec/t3code-desktop"
      cp -r --parents node_modules apps/desktop/{node_modules,dist-electron} "$out/libexec/t3code-desktop"
      find "$out/libexec/t3code-desktop" \( -xtype l -o -name '*.map' \) -delete

      # Shared Electron looks for the server next to the desktop workspace.
      ln -s ${cli}/libexec/t3code/apps/server "$out/libexec/t3code-desktop/apps/server"

      # Electron derives the app name, and with it the safeStorage keyring /
      # Keychain identity, from `productName` or `name`. Use `t3code` like the
      # official builds so encrypted data stays readable across rebrands.
      jq '.name = "t3code" | del(.productName)' apps/desktop/package.json \
        > "$out"/libexec/t3code-desktop/apps/desktop/package.json

      install -Dm444 ${desktopIcon} \
        "$out"/libexec/t3code-desktop/apps/desktop/prod-resources/icon.png
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm755 \
        native/browser-secret/build/${nodeArch}/t3-browser-secret \
        "$out"/libexec/t3code-desktop/apps/desktop/prod-resources/browser-secret/t3-browser-secret

      # Shared Electron uses the unpackaged resource paths in DesktopSnapShot.
      while IFS= read -r file; do
        install -Dm444 "apps/desktop/gnome-extension/$file" \
          "$out/libexec/t3code-desktop/apps/desktop/gnome-extension/$file"
      done < <(jq -r '.files[]' apps/desktop/gnome-extension/bundle.json)

      # The setup code rejects symlinks, including for bundled helpers.
      install -Dm755 ${lib.getExe captureHelpers.kde} \
        "$out/libexec/t3code-desktop/native/kde-snap-shot/target/release/t3-kde-snap-shot"
      install -Dm755 ${lib.getExe captureHelpers.hyprland} \
        "$out/libexec/t3code-desktop/native/hyprland-snap-shot/target/release/t3-hyprland-snap-shot"
      cp -r ${captureHelpers.hyprland}/share/t3code/hyprland-capture/protocols \
        "$out/libexec/t3code-desktop/native/hyprland-snap-shot/"
    ''
    + ''
      makeWrapper ${lib.getExe electron} "$out"/bin/t3code-desktop \
        --add-flags "$out"/libexec/t3code-desktop/apps/desktop \
        --set-default T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code-desktop" \
        --inherit-argv0
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # Shared Electron looks for the Apple Speech helper in the source tree layout.
      helper=native/apple-speech/build/${nodeArch}/t3-apple-speech
      install -Dm755 "$helper" "$out/libexec/t3code-desktop/$helper"
    ''
    + ''
      install -Dm444 ${desktopIcon} \
        "$out"/share/icons/hicolor/1024x1024/apps/t3code.png
      install -Dm444 assets/prod/logo.svg \
        "$out"/share/icons/hicolor/scalable/apps/t3code.svg

      runHook postInstall
    '';

    doInstallCheck = stdenv.hostPlatform.isLinux && stdenv.buildPlatform.canExecute stdenv.hostPlatform;
    installCheckPhase = ''
      runHook preInstallCheck

      # Electron can expose missing C++ dependencies that standalone Node masks.
      cd "$out/libexec/t3code-desktop/apps/server"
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
        startupNotify = true;
        startupWMClass = "com.t3tools.T3Code";
        categories = [ "Development" ];
        mimeTypes = [ "x-scheme-handler/t3code" ];
      })
    ];

    passthru = {
      inherit appName captureHelpers;
    };

    meta = {
      description = "Minimal web GUI for coding agents";
      inherit (cli.meta)
        homepage
        downloadPage
        changelog
        license
        sourceProvenance
        maintainers
        platforms
        ;
      mainProgram = "t3code-desktop";
      mainDarwinApp = "${appName}.app";
    };
  }
)
