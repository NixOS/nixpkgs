{
  lib,
  stdenv,
  stdenvNoCC,
  alsa-lib,
  bash,
  bubblewrap,
  cacert,
  cascadia-code,
  closureInfo,
  cmake,
  coreutils,
  curl,
  rustPlatform,
  applyPatches,
  runCommand,
  fetchFromGitHub,
  fetchurl,
  fetchPnpmDeps,
  pnpm_11,
  pnpmConfigHook,
  nodejs_24,
  cargo-tauri,
  callPackage,
  pkg-config,
  jq,
  wrapGAppsHook3,
  glib-networking,
  libayatana-appindicator,
  dbus,
  webkitgtk_4_1,
  openssl,
  sqlite,
  git,
  xdg-utils,
  tectonic,
  biber-for-tectonic,
  pandoc,
  typst,
  tinymist,
  texlab,
  liberation_ttf_v2,
  woff2,
}:

let
  bundledNotices = import ./bundled-notices.nix { inherit fetchurl; };
  taskPrograms = [
    bash
    coreutils
    curl
    git
    nodejs_24
  ];
  taskClosure = closureInfo {
    rootPaths = taskPrograms ++ [
      cacert
      tectonic
      biber-for-tectonic
      pandoc
      typst
    ];
  };
  sandboxEnv = {
    OLEAFLY_NIX_SANDBOX_BWRAP = lib.getExe bubblewrap;
    OLEAFLY_NIX_SANDBOX_CLOSURE = "${taskClosure}/store-paths";
    OLEAFLY_NIX_SANDBOX_SHELL = "${bash}/bin/sh";
    OLEAFLY_NIX_SANDBOX_TRUE = lib.getExe' coreutils "true";
    OLEAFLY_NIX_SANDBOX_PATH = lib.makeBinPath taskPrograms;
    OLEAFLY_NIX_SANDBOX_CERTS = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  };
in

assert lib.assertMsg (lib.all (version: builtins.match "[0-9]+[.][0-9]+[.][0-9]+" version != null) [
  typst.version
  tinymist.version
  texlab.version
]) "Oleafly's externally managed tools require numeric major.minor.patch versions";

assert lib.assertMsg (
  lib.versions.majorMinor typst.version == lib.versions.majorMinor tinymist.version
) "Oleafly's packaged Typst and Tinymist must support the same minor line";

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "oleafly";
  version = "0.4.15";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Oleafly";
    repo = "Oleafly";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bV56aD+qFKb8YLmu7tpD31ATVMrPeIxVUPBHaCVKzyQ=";
  };

  patches = [
    ./writable-template-copies.patch
    ./nix-managed-updater.patch
    ./nix-quick-capture.patch
    ./nix-sandbox-runtime.patch
    ./sqlite-foreign-keys.patch
  ];

  cargoHash = "sha256-gObETnZs8yACQl2+kmV3a23kGdnyTtFR0w7Yl3qnkbE=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 5;
    hash = "sha256-wbyUll2ncXbgdUl8zBCy24MOgy/9iUztjlvchcjGTzg=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    cmake
    rustPlatform.bindgenHook
    pkg-config
    jq
    wrapGAppsHook3
  ];

  # Only the whisper-rs-sys Cargo build script invokes CMake.
  dontUseCmakeConfigure = true;

  buildInputs = [
    alsa-lib
    dbus
    openssl
    webkitgtk_4_1
    glib-networking
    # Tauri's deb bundler looks up the tray library via pkg-config.
    libayatana-appindicator
    sqlite
  ];

  postPatch = ''
    cp ${finalAttrs.passthru.toolchainCatalog} src-tauri/resources/typst-toolchain.json

    # The frontend is built separately so Rust packaging changes do not rebuild it.
    jq '.build.beforeBuildCommand = "" | .bundle.createUpdaterArtifacts = false | del(.plugins.updater)' \
      src-tauri/tauri.conf.json > tauri.conf.json.tmp
    mv tauri.conf.json.tmp src-tauri/tauri.conf.json

    # These describe vendor binaries that are not shipped by this package.
    rm src-tauri/resources/licenses/{pandoc-3.9.0.2-SOURCE.md,tinymist-0.15.8-LICENSE}

    # The upstream launcher resolves the adjacent CLI and desktop wrappers.
    substituteInPlace src-tauri/linux/oleafly \
      --replace-fail 'dirname ' '${lib.getExe' coreutils "dirname"} ' \
      --replace-fail 'readlink -f' '${lib.getExe' coreutils "readlink"} -f'

    # Tauri's build script stages the compilers even when making no AppImage.
    # Use Nix-built tools, not scripts/fetch-*.sh's prebuilt downloads.
    mkdir -p src-tauri/binaries
    ln -s ${lib.getExe tectonic} src-tauri/binaries/tectonic-${stdenv.hostPlatform.rust.rustcTarget}
    ln -s ${lib.getExe pandoc} src-tauri/binaries/pandoc-${stdenv.hostPlatform.rust.rustcTarget}
    ln -s ${lib.getExe typst} src-tauri/binaries/typst-${stdenv.hostPlatform.rust.rustcTarget}
    ln -s ${lib.getExe biber-for-tectonic} src-tauri/binaries/tectonic-biber-${stdenv.hostPlatform.rust.rustcTarget}
  '';

  preBuild = ''
    cp -r ${finalAttrs.passthru.frontend} dist
  '';

  buildAndTestSubdir = "src-tauri";

  # Upstream uses a single codegen unit and fat LTO for bundle size. Thin LTO
  # permits parallel code generation for this large desktop crate.
  env = sandboxEnv // {
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    CARGO_PROFILE_RELEASE_LTO = "thin";
    # Do not specialize the bundled whisper.cpp to the build machine's CPU.
    GGML_NATIVE = "OFF";
    LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
    OLEAFLY_NIX_MANAGED_UPDATES = "1";
    OLEAFLY_NIX_DESKTOP_LAUNCHER = "${placeholder "out"}/bin/oleafly-desktop";
  };

  passthru = {
    sandboxEnvironment = sandboxEnv;

    patchedSource = applyPatches {
      name = "oleafly-patched-source-${finalAttrs.version}";
      inherit (finalAttrs) src patches;
    };

    languageServerEnvironment = {
      OLEAFLY_TEXLAB = lib.getExe texlab;
      OLEAFLY_TINYMIST = lib.getExe tinymist;
    };

    toolchainCatalog = runCommand "oleafly-toolchain-catalog.json" { nativeBuildInputs = [ jq ]; } ''
      jq -e --arg typstVersion ${lib.escapeShellArg typst.version} \
        --arg tinymistVersion ${lib.escapeShellArg tinymist.version} \
        --arg typstMinor ${lib.escapeShellArg (lib.versions.majorMinor typst.version)} \
        -f ${./toolchain-catalog.jq} \
        ${finalAttrs.src}/src-tauri/resources/typst-toolchain.json > "$out"
    '';

    tests = {
      toolchain = callPackage ./toolchain-tests.nix {
        inherit (finalAttrs.passthru) patchedSource toolchainCatalog languageServerEnvironment;
        inherit typst tinymist texlab;
      };

      templates = callPackage ./template-tests.nix {
        inherit (finalAttrs.passthru) patchedSource;
      };

      install = callPackage ./tests.nix {
        package = finalAttrs.finalPackage;
        inherit sqlite;
      };
    };

    frontend = stdenvNoCC.mkDerivation {
      pname = "oleafly-frontend";
      # Keep Rust-only fixes out of the frontend's cache key.
      inherit (finalAttrs) version src pnpmDeps;
      patches = [
        ./nix-managed-updater-ui.patch
        ./generic-llamacpp-icon.patch
      ];
      env = {
        NODE_OPTIONS = "--max-old-space-size=8192";
      };
      nativeBuildInputs = [
        nodejs_24
        pnpm_11
        pnpmConfigHook
        woff2
      ];
      buildPhase = ''
        runHook preBuild

        # Excalidraw's copies carry ambiguous vendor notices in their name
        # tables. Use the same families from Nixpkgs' OFL releases instead.
        fonts=node_modules/@excalidraw/excalidraw/dist/prod/fonts
        mkdir -p "$TMPDIR/drawing-fonts"
        for family in CascadiaCode LiberationSans; do
          case "$family" in
            CascadiaCode) source=${cascadia-code}/share/fonts/truetype ;;
            LiberationSans) source=${liberation_ttf_v2}/share/fonts/truetype ;;
          esac
          cp "$source/$family-Regular.ttf" "$TMPDIR/drawing-fonts/$family-Regular.ttf"
          woff2_compress "$TMPDIR/drawing-fonts/$family-Regular.ttf"
        done
        test -f "$fonts/Cascadia/CascadiaCode-Regular.woff2"
        test -f "$fonts/Liberation/LiberationSans-Regular.woff2"
        install -m644 "$TMPDIR/drawing-fonts/CascadiaCode-Regular.woff2" "$fonts/Cascadia/"
        install -m644 "$TMPDIR/drawing-fonts/LiberationSans-Regular.woff2" "$fonts/Liberation/"

        VITE_OLEAFLY_NIX_MANAGED_UPDATES=1 pnpm build
        cmp "$TMPDIR/drawing-fonts/CascadiaCode-Regular.woff2" dist/excalidraw/fonts/Cascadia/CascadiaCode-Regular.woff2
        cmp "$TMPDIR/drawing-fonts/LiberationSans-Regular.woff2" dist/excalidraw/fonts/Liberation/LiberationSans-Regular.woff2
        runHook postBuild
      '';
      doCheck = true;
      checkPhase = ''
        runHook preCheck
        pnpm exec vitest run --maxWorkers=2 \
          src/lib/language-service/runtime-profile.test.ts \
          src/lib/language-service/json-rpc.test.ts \
          src/lib/analysis/tinymist-matching.test.ts \
          src/lib/analysis/language-service-controller.test.ts \
          src/lib/language-service/tauri-transport.validation.test.ts \
          src/lib/skills.test.ts \
          src/lib/updater.test.ts \
          src/components/layout/UpdateChecker.test.tsx \
          src/components/layout/UpdateWindow.test.tsx \
          src/components/ai/ProviderLogo.test.tsx
        # Agent Skills names must match their immutable resource directories.
        node --input-type=module <<'JS'
        import assert from 'node:assert/strict';
        import { readdirSync, readFileSync } from 'node:fs';
        const root = 'src-tauri/resources/skills';
        const skills = readdirSync(root, { withFileTypes: true }).filter(e => e.isDirectory());
        assert(skills.length > 0);
        for (const { name } of skills) {
          const content = readFileSync(root + '/' + name + '/SKILL.md', 'utf8');
          const declared = content.match(/^name: (.+)$/m)?.[1];
          assert.equal(declared, name);
          assert(name.length <= 64 && /^[a-z0-9]+(-[a-z0-9]+)*$/.test(name), name);
        }
        console.log('Validated ' + skills.length + ' bundled Agent Skills names');
        JS
        (cd node_modules && sha256sum --check ${./wasm.sha256})
        node ${./check-wasm.mjs} dist ${./wasm.sha256} ${./wasm-inline.sha256}
        grep -rlF 'Update Oleafly through Nix' dist/assets --include='*.js'
        if grep -rlF 'M600 392L504.249 558L504.137' dist/assets --include='*.js'; then
          echo 'Unexpected llama.cpp brand mark in frontend output' >&2
          exit 1
        fi
        runHook postCheck
      '';
      installPhase = ''
        runHook preInstall
        cp -r dist "$out"

        # Preserve notices for the npm-distributed WebAssembly components.
        for component in harper.js hunspell-asm pdfjs-dist; do
          install -Dm644 "node_modules/$component/LICENSE" "$out/third-party/$component/LICENSE"
        done
        install -Dm644 node_modules/.pnpm/pica@7.1.1/node_modules/pica/LICENSE \
          "$out/third-party/pica/LICENSE"
        for folder in wasm cmaps iccs standard_fonts; do
          mkdir -p "$out/third-party/pdfjs-dist/$folder"
          install -m644 node_modules/pdfjs-dist/$folder/LICENSE* \
            "$out/third-party/pdfjs-dist/$folder/"
        done
        runHook postInstall
      '';
    };

  };

  # Exercise the resolver against builder-owned binaries and probe the Nix-store tools.
  # The rest of the desktop suite includes GUI/network integration tests.
  doCheck = true;
  nativeCheckInputs = [ nodejs_24 ];
  preCheck = ''
    cp ${./external-server-tests.rs} src-tauri/src/language_service/external/nix_tests.rs
    printf '\n#[cfg(test)]\nmod nix_tests;\n' >> src-tauri/src/language_service/external.rs
    export NIX_CHECK_TEXLAB_VERSION=${lib.escapeShellArg texlab.version}
    export NIX_CHECK_TINYMIST_VERSION=${lib.escapeShellArg tinymist.version}
    export NIX_CHECK_TYPST_VERSION=${lib.escapeShellArg typst.version}
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        key: value: "export ${key}=${lib.escapeShellArg value}"
      ) finalAttrs.passthru.languageServerEnvironment
    )}
  '';
  cargoTestFlags = [ "--lib" ];
  checkFlags = [
    "acp::tests::store::"
    "daemon_handoff::tests::nix_background_helper_uses_the_wrapped_desktop"
    "language_service::external::"
    "library_db::tests::thread_mirrors_resync_list_search_and_archive"
    "quick_capture::tests::nix_quick_capture_uses_the_wrapped_desktop"
    "updater::tests::nix_managed_update_commands_reject_without_a_plugin"
    "usage_report::tests::legacy_rows_migrate_without_inventing_cache_counters"
  ];

  # Only the application needs GApps; leave the tool symlinks intact so the
  # sandbox can resolve directly into the read-only task runtime closure.
  dontWrapGApps = true;

  preFixup = ''
    gappsWrapperArgs+=(
      # The Linux tray loads AppIndicator by soname at runtime.
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
      --prefix PATH : ${
        lib.makeBinPath [
          git
          # ACP agent discovery and npm-based bridges need Node at runtime.
          nodejs_24
          xdg-utils
        ]
      }
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          key: value: "--set ${key} ${lib.escapeShellArg value}"
        ) finalAttrs.passthru.languageServerEnvironment
      )}
    )
  '';

  postFixup = ''
    wrapGApp "$out/bin/oleafly-desktop"
    wrapGApp "$out/bin/oleafly-cli"
  '';

  postInstall = ''
    docDir="$out/share/doc/oleafly"
    mkdir -p "$docDir"
    install -m644 LICENSE NOTICE THIRD_PARTY_LICENSES.md "$docDir/"
    install -Dm644 src-tauri/resources/typst-toolchain.json "$out/share/oleafly/typst-toolchain.json"
    cp -r --no-preserve=mode ${finalAttrs.passthru.frontend}/third-party "$docDir/"
    install -Dm644 ${./wasm-sources.md} "$docDir/third-party/SOURCES.md"
    # Dictation links the whisper.cpp sources that Cargo vendors with whisper-rs-sys.
    install -Dm644 ${finalAttrs.cargoDeps}/source-registry-*/whisper-rs-sys-*/whisper.cpp/LICENSE \
      "$docDir/third-party/whisper.cpp/LICENSE"
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        path: notice: ''install -Dm644 ${notice} "$docDir/third-party/"${lib.escapeShellArg path}''
      ) bundledNotices
    )}
    install -Dm644 public/dictionaries/README.md "$docDir/third-party/dictionaries/README.md"
    install -m644 "$docDir/third-party/hunspell-asm/hunspell-COPYING" \
      "$docDir/third-party/dictionaries/de_DE/GPL-3.0.txt"
    install -Dm644 public/latex-intelligence/manifest.json "$docDir/third-party/unimath/manifest.json"
    install -Dm644 ${liberation_ttf_v2}/share/doc/liberation-fonts-${liberation_ttf_v2.version}/LICENSE \
      "$docDir/third-party/excalidraw/fonts/LiberationSans-OFL.txt"
    install -Dm644 ${./font-notices.md} "$docDir/third-party/excalidraw/fonts/README.md"
    mkdir -p "$docDir/third-party/csl"
    install -m644 src/assets/csl/{README.md,*.csl} "$docDir/third-party/csl/"

    # Preserve the original upstream notices, with a separate Nix distribution addendum.
    tar -xOf ${pandoc.src} pandoc-cli-${pandoc.version}/COPYING.md > "$docDir/pandoc-COPYING.md"
    substitute ${./nixpkgs-notices.md} "$docDir/NIXPKGS.md" \
      --subst-var-by pandocVersion ${lib.escapeShellArg pandoc.version} \
      --subst-var-by tinymistVersion ${lib.escapeShellArg tinymist.version}
    install -Dm644 "$docDir/NIXPKGS.md" "$out/lib/Oleafly/resources/licenses/NIXPKGS.md"
    install -Dm644 "$docDir/pandoc-COPYING.md" "$out/lib/Oleafly/resources/licenses/pandoc-COPYING.md"
    substituteInPlace "$out"/share/applications/*.desktop \
      --replace-fail 'Exec=oleafly-desktop ' "Exec=$out/bin/oleafly-desktop "
    substituteInPlace \
      "$out"/share/kio/servicemenus/*.desktop \
      "$out"/share/nemo/actions/*.nemo_action \
      --replace-fail /usr/bin/oleafly-desktop "$out/bin/oleafly-desktop"

    # Do not retain copies of the tools staged by build.rs / the deb bundler.
    for tool in tectonic pandoc typst; do
      rm "$out/libexec/oleafly/$tool"
    done
    ln -s ${lib.getExe tectonic} "$out/libexec/oleafly/tectonic"
    ln -s ${lib.getExe pandoc} "$out/libexec/oleafly/pandoc"
    ln -s ${lib.getExe typst} "$out/libexec/oleafly/typst"
    rm "$out/bin/tectonic-biber"
    ln -s ${lib.getExe biber-for-tectonic} "$out/bin/tectonic-biber"
  '';

  meta = {
    description = "Desktop workspace for writing research papers in LaTeX, Typst, and Markdown";
    homepage = "https://oleafly.com";
    changelog = "https://github.com/Oleafly/Oleafly/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      agpl3Plus # Application
      cc-by-sa-30 # CSL styles
      lppl13c # Modified unimathsymbols catalog (LPPL 1.3 or later)
      ofl # Bundled fonts
      gpl3Only # German dictionary (GPL-2.0 or GPL-3.0)
      mpl20 # French dictionary
    ];
    # Rust/TypeScript are built here; npm supplies the documented WASM assets.
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
    maintainers = [ lib.maintainers.robertodr ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "oleafly";
  };
})
