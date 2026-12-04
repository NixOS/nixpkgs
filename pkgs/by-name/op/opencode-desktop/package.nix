{
  actool,
  autoPatchelfHook,
  bun,
  copyDesktopItems,
  electron_44,
  lib,
  makeBinaryWrapper,
  makeDesktopItem,
  models-dev,
  nodejs,
  opencode,
  rcodesign,
  stdenv,
  stdenvNoCC,
  writableTmpDirAsHomeHook,
  zstd,

  commandLineArgs ? "",
}:

let
  electron = electron_44;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "opencode-desktop";
  inherit (opencode)
    version
    src
    bunDeps
    ;

  __structuredAttrs = true;
  strictDeps = true;

  # The musl prebuilts ship libc.musl-*.so.1 SONAMEs that autoPatchelfHook can't
  # resolve on glibc systems. They aren't loaded at runtime on the host libc anyway.
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-*.so.*" ];

  postPatch =
    # Relax Bun version check to be a warning instead of an error
    ''
      substituteInPlace packages/script/src/index.ts \
        --replace-fail 'throw new Error(`This script requires bun@''${expectedBunVersionRange}' \
                       'console.warn(`Warning: This script requires bun@''${expectedBunVersionRange}'
    ''
    + lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
      substituteInPlace packages/desktop/script/utils.ts \
        --replace-fail 'await $`codesign --force --sign - ''${dest}`' 'true'
      # postFixup signs with rcodesign; codesign is unavailable in the sandbox.
      substituteInPlace packages/desktop/electron-builder.config.ts \
        --replace-fail 'resetAdHocDarwinSignature: true' 'resetAdHocDarwinSignature: false'
    ''
    + lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
      substituteInPlace \
        packages/desktop/src/main/windows/appearance.ts \
        packages/desktop/src/main/windows/early.ts \
        packages/desktop/src/main/service/desktop-cli.ts \
        packages/desktop/src/main/service/sidecar-probe.ts \
        --replace-fail "process.resourcesPath" "'$out/opt/opencode-desktop/resources'"
    '';

  nativeBuildInputs = [
    bun
    nodejs # for patchShebangs node_modules
    makeBinaryWrapper
    writableTmpDirAsHomeHook
    zstd
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [
    actool
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isLinux [
    autoPatchelfHook
    copyDesktopItems
  ];

  buildInputs = lib.optionals stdenvNoCC.hostPlatform.isLinux [
    (lib.getLib stdenv.cc.cc)
  ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    NODE_OPTIONS = "--max-old-space-size=4096";
    OPENCODE_CHANNEL = "prod";
    MODELS_DEV_API_JSON = "${models-dev}/dist/_api.json";
    OPENCODE_DISABLE_MODELS_FETCH = true;
    OPENCODE_VERSION = finalAttrs.version;
  };

  configurePhase = ''
    runHook preConfigure

    export BUN_INSTALL_CACHE_DIR="$(mktemp -d)"
    tar --zstd --no-same-owner \
      -xf "$bunDeps/bun-cache.tar.zst" \
      -C "$BUN_INSTALL_CACHE_DIR"
    bun install \
      --filter './' \
      --filter './packages/app' \
      --filter './packages/cli' \
      --filter './packages/desktop' \
      --offline \
      --frozen-lockfile \
      --ignore-scripts
    patchShebangs node_modules
    patchShebangs packages/*/node_modules

    runHook postConfigure
  '';

  preBuild = lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
    # Patch electron-builder to skip code signing on macOS.
    # The nix sandbox on public Darwin builders cannot spawn
    # `security find-identity` — trying gives spawn EPERM.
    # We patch the compiled JS to make getValidIdentities a no-op.
    for f in $(find node_modules -path "*/app-builder-lib/out/codeSign/macCodeSign.js" -type f 2>/dev/null); do
      substituteInPlace "$f" \
        --replace-fail "async function getValidIdentities" \
        "async function getValidIdentities() { return []; }; async function getValidIdentities_DISABLED"
    done
  '';

  buildPhase = ''
    runHook preBuild

    cd packages/desktop

    # Copy prod icons
    mkdir -p resources/icons
    cp -R icons/prod/* resources/icons/

    cli_package=$(bun -e 'import { getCurrentCli } from "./script/utils.ts"; console.log(getCurrentCli().package.replace("@opencode/", ""))')
    mkdir -p "../cli/dist/$cli_package/bin"
    cp ${lib.getExe opencode} "../cli/dist/$cli_package/bin/opencode"
    echo '{"version":"${opencode.version}"}' > "../cli/dist/$cli_package/package.json"

    # Build with electron-vite
    bun run build

    # Package with electron-builder (unpacked directory mode)
    cp -r ${electron.dist} "$HOME/.electron-dist"
    chmod -R u+w $HOME/.electron-dist

    npx electron-builder --dir \
      --config=electron-builder.config.ts \
      --config.electronDist="$HOME/.electron-dist" \
      --config.electronVersion=${electron.version} \
      ${lib.optionalString stdenvNoCC.hostPlatform.isDarwin "--config.mac.identity=null"}

    cd ../..

    runHook postBuild
  '';

  desktopItems = lib.optional stdenvNoCC.hostPlatform.isLinux (makeDesktopItem {
    name = "ai.opencode.desktop";
    desktopName = "OpenCode";
    exec = "opencode-desktop %U";
    icon = "opencode-desktop";
    startupWMClass = "ai.opencode.desktop";
    categories = [ "Development" ];
    mimeTypes = [ "x-scheme-handler/opencode" ];
  });

  installPhase =
    let
      appDir = if stdenvNoCC.hostPlatform.isAarch64 then "linux-arm64-unpacked" else "linux-unpacked";
    in
    lib.concatLines [
      ''
        runHook preInstall
      ''
      (lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
        mkdir -p $out/Applications $out/bin
        mv packages/desktop/dist/mac-*/OpenCode.app $out/Applications/OpenCode.app
        makeWrapper $out/Applications/OpenCode.app/Contents/MacOS/OpenCode $out/bin/opencode-desktop
      '')
      (lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
        mkdir -p $out/opt/opencode-desktop
        appDir="packages/desktop/dist/${appDir}"
        [ -d "$appDir" ] || { echo "no electron-builder output dir found: $appDir"; exit 1; }
        cp -r "$appDir/resources" $out/opt/opencode-desktop/

        for size in 32 64 128; do
          install -Dm644 \
            packages/desktop/resources/icons/''${size}x''${size}.png \
            $out/share/icons/hicolor/''${size}x''${size}/apps/opencode-desktop.png
        done
        for size in 30 44 71 89 107 142 150 284 310; do
          install -Dm644 \
            packages/desktop/resources/icons/Square''${size}x''${size}Logo.png \
            $out/share/icons/hicolor/''${size}x''${size}/apps/opencode-desktop.png
        done

        makeWrapper ${lib.getExe electron} $out/bin/opencode-desktop \
          --inherit-argv0 \
          --set ELECTRON_FORCE_IS_PACKAGED 1 \
          --add-flags $out/opt/opencode-desktop/resources/app.asar \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true --wayland-text-input-version=3}}" \
          --add-flags ${lib.escapeShellArg commandLineArgs}
      '')
      ''
        runHook postInstall
      ''
    ];

  stripDebugList = lib.optionals stdenvNoCC.hostPlatform.isDarwin [
    "Applications/OpenCode.app/Contents/MacOS"
  ];

  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    ${lib.getExe rcodesign} sign $out/Applications/OpenCode.app
  '';

  meta = {
    description = "AI coding agent desktop client";
    homepage = "https://opencode.ai";
    inherit (opencode.meta)
      changelog
      license
      maintainers
      platforms
      ;
    mainProgram = "opencode-desktop";
  };
})
