{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  rustc,
  cargo,
  fetchNpmDeps,
  npmHooks,
  # Upstream workbench/console/package.json requires engines.node >= 24.
  nodejs_24,
  # Upstream scripts/package-linux.mjs targets Electron 45 (45.3.0).
  electron_45,
  # Must match wasm-bindgen = 0.2.130 in native-paint/ocr-wasm/Cargo.lock.
  wasm-bindgen-cli_0_2_130,
  pkg-config,
  makeWrapper,
  desktop-file-utils,
  librsvg,
  freetype,
  lcms2,
  zlib,
  xdg-utils,
  libGL,
  vulkan-loader,
  pciutils,
  playwright-driver,
  openimagedenoise,
  versionCheckHook,
  withOidn ? true,
}:

let
  consoleRoot = "workbench/console";
  paintRoot = "${consoleRoot}/native-paint";
  npmConfigHook = (npmHooks.override { nodejs = nodejs_24; }).npmConfigHook;

  chromeDir =
    {
      x86_64-linux = "chrome-headless-shell-linux64";
      aarch64-linux = "chrome-headless-shell-linux-arm64";
    }
    .${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  playwrightHeadlessShell = "${playwright-driver.components.chromium-headless-shell}/${chromeDir}/chrome-headless-shell";
  playwrightBrowserVersion = playwright-driver.browsersJSON."chromium-headless-shell".browserVersion;
in
# Use stdenv.mkDerivation with cargoSetupHook and npmConfigHook instead of
# buildRustPackage or buildNpmPackage: Arachne combines an Electron frontend,
# npm runtime deps (with no `build` script), and two separate Rust workspaces
# producing native ELFs plus 8 wasm32 kernels in a custom resources/workspace
# layout. Upstream's package:linux script downloads runtimes online and builds
# .deb packages, so it cannot be run directly in the Nix sandbox.
stdenv.mkDerivation (finalAttrs: {
  pname = "arachne";
  version = "0.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "AvroraCL";
    repo = "arachne";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Vd6930UABJwLg1vxSIS2HlO7Ma7/uV+KiPIFf04Wp3w=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    pname = "${finalAttrs.pname}-native-paint";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/${paintRoot}";
    hash = "sha256-3dnpYMGX3e6A2RxfRaWUerA3BF/b0fXJYagkQC7t12A=";
  };
  cargoRoot = paintRoot;

  env = {
    # Ensure nested cargo invocations inside upstream build-tools stay offline.
    CARGO_NET_OFFLINE = "true";
    # Prefer nixpkgs' dynamic liblcms2 over lcms2-sys's bundled static build.
    LCMS2_LIB_DIR = "${lib.getLib lcms2}/lib";
    ocrCargoDeps = rustPlatform.fetchCargoVendor {
      pname = "${finalAttrs.pname}-ocr-wasm";
      inherit (finalAttrs) version src;
      sourceRoot = "${finalAttrs.src.name}/${paintRoot}/ocr-wasm";
      hash = "sha256-gDtAdBofd6Q/QVS0cVf+B1KhVtjZfF/6xuGTtW3kQ90=";
    };
  };

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) pname version src;
    sourceRoot = "${finalAttrs.src.name}/${consoleRoot}";
    hash = "sha256-6A+SJkd9Tdjp2crTdher9XEZdUEAFGieWwFUkE/YlQI=";
  };
  npmRoot = consoleRoot;
  # Skip lifecycle scripts for unused devDependencies (e.g. sharp).
  npmFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustc
    rustc.llvmPackages.lld
    cargo
    wasm-bindgen-cli_0_2_130
    npmConfigHook
    nodejs_24
    pkg-config
    makeWrapper
    desktop-file-utils
    librsvg
  ];

  buildInputs = [
    freetype
    lcms2
    zlib
  ];

  postPatch = ''
    # Upstream pins a local freetype-sys via [patch.crates-io] that extracts
    # bundled FreeType/libpng tarballs. Replace its build.rs to link nixpkgs'
    # freetype without modifying Cargo.lock or the Rust bindings.
    rm ${paintRoot}/vendor/freetype-sys/freetype-*.tar.xz
    rm ${paintRoot}/vendor/freetype-sys/libpng-*.tar.xz
    cat > ${paintRoot}/vendor/freetype-sys/build.rs <<'EOF'
    fn main() {
        println!("cargo:rustc-link-lib=freetype");
    }
    EOF

    # Delete all 8 prebuilt WebAssembly kernels and the sole wasm-bindgen JS
    # glue file (serial-ocr-loader.mjs, paired with serial-ocr.wasm). All other
    # public/*.mjs files are hand-written JS sources; all 8 kernels and the OCR
    # loader are rebuilt from source in buildPhase.
    rm -f \
      ${consoleRoot}/public/chromove-dds.wasm \
      ${consoleRoot}/public/image-move-kernel.wasm \
      ${consoleRoot}/public/neural-render.wasm \
      ${consoleRoot}/public/project-transaction-kernel.wasm \
      ${consoleRoot}/public/serial-ocr.wasm \
      ${consoleRoot}/public/serial-ocr-loader.mjs \
      ${consoleRoot}/public/stroke-kernel.wasm \
      ${consoleRoot}/public/update-policy.wasm \
      ${consoleRoot}/public/uv-selection-kernel.wasm

    # Hide Electron's native menu bar on Linux so it does not duplicate the
    # workbench's built-in top bar (upstream only hides it inside bindTitleMenus
    # on win32). Disable autoHideMenuBar so Alt painting shortcuts do not pop
    # the native bar back open, while keeping application menu accelerators.
    substituteInPlace ${consoleRoot}/release-support/windows/main.mjs \
      --replace-fail \
        "if(process.platform==='win32')bindTitleMenus(win);" \
        "if(process.platform==='win32')bindTitleMenus(win);else if(process.platform==='linux'){win.setAutoHideMenuBar(false);win.setMenuBarVisibility(false);}"

    # ocr-wasm is an independent second Cargo workspace with its own Cargo.lock,
    # so prepare its vendored crates separately.
    (
      cd ${paintRoot}/ocr-wasm
      cargoRoot="" cargoDeps=$ocrCargoDeps cargoSetupPostUnpackHook
      cargoRoot="" cargoDeps=$ocrCargoDeps cargoSetupPostPatchHook
    )
  '';

  buildPhase = ''
    runHook preBuild

    pushd ${paintRoot}
    export CARGO_BUILD_JOBS="$NIX_BUILD_CORES"

    # Use upstream's zero-dependency build-tools to build native binaries/lib and
    # the 7 main WebAssembly kernels (6 Cargo crates + standalone move_preview.rs).
    cargo run --offline --frozen --manifest-path build-tools/Cargo.toml -- native
    cargo run --offline --frozen --manifest-path build-tools/Cargo.toml -- wasm all

    # ocr-wasm is a separate Cargo workspace not managed by build-tools and
    # requires wasm-bindgen to emit both the .wasm and its JS glue loader.
    pushd ocr-wasm
    cargo build --offline --frozen --release --target wasm32-unknown-unknown
    wasm-bindgen --target web --no-typescript --out-dir target/pkg --out-name serial \
      target/wasm32-unknown-unknown/release/arachne_serial_ocr.wasm
    install -Dm644 target/pkg/serial_bg.wasm ../../public/serial-ocr.wasm
    install -Dm644 target/pkg/serial.js ../../public/serial-ocr-loader.mjs
    popd

    popd

    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck

    local tmp_home
    tmp_home="$(mktemp -d)"
    export HOME="$tmp_home"
    export CARGO_BUILD_JOBS="$NIX_BUILD_CORES"

    pushd ${paintRoot}
    # Use the default dev profile (matching upstream .github/workflows/linux.yml):
    # [profile.release] sets panic = "abort", which triggers a Cargo output
    # filename collision (#6313) when testing arachne-cli against its bin target.
    # Build the sibling dev arachne-paint-tools and libarachne_paint.so so
    # arachne-cli's ignored workbench round-trip test finds them next to
    # target/debug/arachne.
    cargo build --offline --frozen -p arachne_paint --lib --bin arachne-paint-tools
    cargo test --offline --frozen -p arachne_paint --lib
    cargo test --offline --frozen -p arachne-cli -- --include-ignored
    popd

    # Run a core offline subset of JS unit tests; the full `npm test` suite is
    # not run because many suites require sharp, git metadata, or headless
    # browser/desktop fixtures. ocr-wasm's standalone wasm32 crate tests are
    # likewise skipped here.
    pushd ${consoleRoot}
    node --test \
      tests/serial-ocr.test.mjs \
      tests/chromove-dds.test.mjs \
      tests/extensions.test.mjs \
      tests/release-paths.test.mjs \
      tests/window-state.test.mjs \
      tests/windows-close-check.test.mjs
    popd

    rm -rf "$tmp_home"

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    local resources="$out/lib/arachne/resources"
    local app="$resources/app"
    local workspace="$resources/workspace"
    local target="$workspace/${consoleRoot}"
    mkdir -p "$app" "$target/node_modules" "$resources/runtime/node/bin" "$resources/runtime/browser"

    cp workspace-paths.json LICENSE THIRD_PARTY.md "$workspace/"
    cp -r ${consoleRoot}/release-support/licenses "$resources/licenses"

    cp ${consoleRoot}/*.mjs ${consoleRoot}/package.json ${consoleRoot}/package-lock.json "$target/"
    cp -r ${consoleRoot}/public "$target/public"
    install -Dm755 ${consoleRoot}/arachne "$target/arachne"
    install -Dm755 ${consoleRoot}/arachne-paint-tools "$target/arachne-paint-tools"
    install -Dm755 ${consoleRoot}/libarachne_paint.so "$target/libarachne_paint.so"

    # Use nixpkgs' playwright-driver paired with its matching Chromium headless
    # shell instead of upstream's pinned Playwright 1.58.2 and x86_64-only
    # browser download. stage.mjs copies runtime npm deps, runs upstream
    # bundleWorkbench/stagePackages and stage-release-demo at a fixed epoch,
    # writes a deterministic build-info.json with an $out-derived UUIDv5
    # buildId and updateKey = null (disabling the built-in self-updater), and
    # rasterizes menu-icons.json with librsvg (rsvg-convert) instead of sharp.
    node ${./stage.mjs} \
      "$PWD/${consoleRoot}" \
      "$workspace" \
      "$resources" \
      "$out" \
      "${finalAttrs.version}" \
      "linux-${if stdenv.hostPlatform.isAarch64 then "arm64" else "x64"}" \
      "${electron_45.version}" \
      "${nodejs_24.version}" \
      "${playwrightBrowserVersion}" \
      "${playwright-driver}"

    for f in main.mjs preload.cjs project-file.mjs window-state.mjs download-target.mjs close-check.mjs native-service.mjs; do
      cp "${consoleRoot}/release-support/windows/$f" "$app/$f"
    done
    cp ${consoleRoot}/release-support/windows/app.json "$app/package.json"
    cp ${consoleRoot}/release-support/windows/arachne-desktop.png "$app/arachne.png"

    # server.mjs invokes xdg-open to open project folders.
    makeWrapper "${lib.getExe nodejs_24}" "$resources/runtime/node/bin/node" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}"

    # plugins/runtime.mjs checks the browser path with lstatSync().isFile(), so
    # it must be a regular wrapper file rather than a symlink. Expose dynamic
    # graphics libraries loaded at runtime by headless WebGL/WebGPU.
    makeWrapper "${playwrightHeadlessShell}" "$resources/runtime/browser/chrome-headless-shell" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libGL
          vulkan-loader
          pciutils
        ]
      }"

    ${lib.optionalString withOidn ''
      mkdir -p "$target/oidn/lib"
      ln -s "${openimagedenoise}/lib/libOpenImageDenoise.so" "$target/oidn/lib/libOpenImageDenoise.so"
    ''}

    # Keep the arachne ELF inside resources/workspace/workbench/console so
    # /proc/self/exe resolves adjacent native tools, workspace-paths.json, and
    # oidn/lib/libOpenImageDenoise.so.
    makeWrapper "$target/arachne" "$out/bin/arachne"

    # Keep Wayland window decorations and IME flags enabled for NIXOS_OZONE_WL
    # users; Electron 45 selects Wayland automatically without
    # --ozone-platform-hint=auto.
    makeWrapper "${lib.getExe electron_45}" "$out/bin/arachne-desktop" \
      --add-flags "$app" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    install -Dm644 ${consoleRoot}/release-support/linux/com.arachne.Workbench.desktop \
      "$out/share/applications/com.arachne.Workbench.desktop"
    desktop-file-validate "$out/share/applications/com.arachne.Workbench.desktop"
    install -Dm644 ${consoleRoot}/release-support/linux/com.arachne.Workbench.xml \
      "$out/share/mime/packages/com.arachne.Workbench.xml"
    install -Dm644 ${consoleRoot}/release-support/windows/arachne-desktop.png \
      "$out/share/icons/hicolor/512x512/apps/com.arachne.Workbench.png"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/arachne";

  installCheckPhase = ''
    runHook preInstallCheck

    local resources="$out/lib/arachne/resources"
    local console="$resources/workspace/${consoleRoot}"
    local node_bin="$resources/runtime/node/bin/node"
    local browser_bin="$resources/runtime/browser/chrome-headless-shell"

    test -f "$node_bin" && test ! -L "$node_bin"
    test -f "$browser_bin" && test ! -L "$browser_bin"

    "$node_bin" --version
    "$browser_bin" --version

    "$node_bin" --input-type=module -e '
      import { execFileSync } from "node:child_process";
      import fs from "node:fs";
      import { createRequire } from "node:module";
      import { pathToFileURL } from "node:url";
      const [pkgJson, expectedPwVer, expectedBrowserVer, buildInfoPath, menuIconsPath] = process.argv.slice(1);
      const req = createRequire(pkgJson);
      const pkg = req("playwright-core/package.json");
      if (pkg.version !== expectedPwVer) {
        throw new Error(`playwright-core version mismatch: expected ''${expectedPwVer}, got ''${pkg.version}`);
      }
      await import(pathToFileURL(req.resolve("playwright-core")).href);
      const buildInfo = JSON.parse(fs.readFileSync(buildInfoPath, "utf8"));
      if (buildInfo.browser !== expectedBrowserVer) {
        throw new Error(`build-info.json browser mismatch: expected ''${expectedBrowserVer}, got ''${buildInfo.browser}`);
      }
      const menuIcons = JSON.parse(fs.readFileSync(menuIconsPath, "utf8"));
      if (Object.keys(menuIcons).length === 0) {
        throw new Error("menu-icons.json is empty");
      }
      execFileSync("xdg-open", ["--version"], { stdio: "inherit" });
    ' "$console/package.json" \
      "${playwright-driver.version}" \
      "${playwrightBrowserVersion}" \
      "$resources/build-info.json" \
      "$resources/app/menu-icons.json"

    test -n "$(find "$console" -name '*.arcplugin' -print -quit)"
    grep -q 'win\.setMenuBarVisibility(false)' "$resources/app/main.mjs"

    "$console/arachne-paint-tools" check-runtime \
      "$console/libarachne_paint.so" \
      "$browser_bin" \
      "$node_bin"

    local tmp_home
    tmp_home="$(mktemp -d)"
    HOME="$tmp_home" XDG_DATA_HOME="$tmp_home/data" "$out/bin/arachne" project list --json >/dev/null
    rm -rf "$tmp_home"

    runHook postInstallCheck
  '';

  meta = {
    description = "AI-native, open, and extensible digital content creation (DCC) platform";
    longDescription = ''
      Arachne is an AI-native, open, and extensible digital content creation
      (DCC) platform built around a shared editable project representation for
      artists and AI agents. Its desktop workbench and native Rust CLI operate
      on the same project data, parallel Rust compute engine, and WebAssembly
      kernels, supporting mesh modeling, UV editing, multi-texture-set layered
      PBR and UDIM painting, 2D drawing, keyframe and rigged animation, native
      path-traced rendering with OIDN denoising, revision-checked CLI edits
      with JSON receipts, and extensible plugins.
    '';
    homepage = "https://github.com/AvroraCL/arachne";
    changelog = "https://github.com/AvroraCL/arachne/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ yankedi ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    # Arachne's native Rust binaries/library and all 8 WebAssembly kernels plus
    # serial-ocr-loader.mjs are built from source; runtime node_modules packages
    # (manifold-3d, xatlas-web, three) include prebuilt WebAssembly bytecode.
    # Prebuilt chromium-headless-shell is referenced as an external runtime
    # dependency from nixpkgs' playwright-driver.
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
    # installPhase executes the freshly built arachne-paint-tools binary to
    # stage demo assets.
    broken = !stdenv.buildPlatform.canExecute stdenv.hostPlatform;
    mainProgram = "arachne-desktop";
  };
})
