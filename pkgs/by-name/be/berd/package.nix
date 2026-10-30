{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  runCommand,
  cargo-tauri,
  cmake,
  pkg-config,
  nodejs_24,
  nodejs-slim_24,
  pnpm_10,
  pnpmConfigHook,
  wrapGAppsHook3,
  makeBinaryWrapper,
  alsa-lib,
  aws-lc,
  bashNonInteractive,
  gtk3,
  libsoup_3,
  webkitgtk_4_1,
  glib-networking,
  gst_all_1,
  onnxruntime,
  sherpa-onnx,
  sqlite,
  zstd,
  goose-cli,
  block-catch,
  cacert,
  coreutils,
  open-apple-macros,
  swift,
  swiftpm,
  xcbuild,
  replaceVars,
  writableTmpDirAsHomeHook,
  nix-update-script,
  jq,
  websocat,
}:

let
  # Upstream pins pnpm 10 (`packageManager` in package.json) and builds with Node.js 24
  # (node-version in .github/workflows/release.yml).
  pnpm = pnpm_10.override {
    nodejs-slim = nodejs-slim_24;
  };

  rustTarget = stdenv.hostPlatform.rust.rustcTarget;

  # The vendored swift-rs the Darwin macro patch applies to; must match src-tauri/Cargo.lock.
  swiftRsVersion = "1.0.7";

  # `cargo test` arguments that skip the given tests
  skipArgs =
    tests:
    lib.optionalString (tests != [ ]) (" -- " + lib.concatMapStringsSep " " (t: "--skip ${t}") tests);

  # Sidecars built from the same Cargo workspace (scripts/prepare-berdctl-sidecar.sh); Berd Call,
  # the voice-call CLI, ships with the app on macOS only.
  sidecarCrates = [
    "berdctl"
    "berd-monitor"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ "berd-call" ];

  # WebKit plays Berd's sounds and voice audio through GStreamer and aborts without an audio
  # sink (the AppImage variant of this is block/berd#195).
  gstreamerPlugins = with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
  ];

  # Tests that can't work in the build sandbox
  # Set an ACL with macOS's /bin/chmod, which the sandbox doesn't allow
  berdctlPluginTestSkips = lib.optionals stdenv.hostPlatform.isDarwin [
    "discovery::tests::write_removes_inherited_macos_acls_before_publishing"
  ];
  berdctlTestSkips = lib.optionals stdenv.hostPlatform.isDarwin [
    "extended_acl_on_file_or_directory_is_rejected_despite_private_modes"
  ];
  berdCallTestSkips =
    lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
      # They expect an empty stderr, but onnxruntime's CPU detection warns there without /sys.
      "global_help_is_successful_and_lists_only_supported_commands"
      "command_help_is_available_in_prefix_and_suffix_forms"
      "version_is_successful_and_machine_readable_as_one_line"
      "suffix_help_after_a_complete_boolean_option_is_successful"
      "local_model_management_is_process_stable_without_network_or_root_creation"
      "unsupported_platform_management_contract_is_process_stable"
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      # Reads the system's Siri voice catalog
      "siri::tests::exact_uninstalled_voice_is_rejected_without_synthesis"
      # Compiles and runs a CoreAudio AudioUnit
      "native_health_latches_offline_render_errors_while_engine_is_running"
    ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "berd";
  version = "0.6.5";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "block";
    repo = "berd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dGpMXPE9qV4rrpdO2VsHeMSoaUKUQCAKeoIhliTC81s=";
  };

  patchFlags = [
    "-p1"
    "-d"
    ".."
  ];

  # Nixpkgs-specific: swift-rs does not yet support external Swift macro plugins, so pass
  # open-apple-macros explicitly (NixOS/nixpkgs#590363) until swift-rs lets consumers pass
  # extra `swift build` arguments (upstream: Brendonovich/swift-rs#87).
  patches = lib.optionals stdenv.hostPlatform.isDarwin [
    (replaceVars ./add-plugin-path-for-swift-macros.patch {
      inherit open-apple-macros;
      berd-version = finalAttrs.version;
      swift-rs-version = swiftRsVersion;
    })
  ];

  # Berd pins the sherpa-onnx Rust bindings at 1.12.40, which segfault against the 2.x C library
  # (its recognizer config structs grew); move them to the bindings for nixpkgs' sherpa-onnx
  # (upstream: block/berd#495).
  cargoPatches = [ ./sherpa-onnx-2.patch ];
  # Cargo.lock patches need the same `-d ..` as `patches` in the vendor fetch.
  depsExtraArgs = { inherit (finalAttrs) patchFlags; };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = "src-tauri";
  cargoHash = "sha256-A0D3PEl+x91ylY4tcLVEZvjoLlulmbgTrruEYfRrBbA=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-CzaBe2MbZnMbBNH0nONVWHSfcq/r19nSsenZLuBr1b4=";
  };

  # Name the stale pin instead of failing on a patch for a missing file.
  prePatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    lockedSwiftRs=$(awk '$0 == "name = \"swift-rs\"" { getline; gsub(/version = |"/, ""); print }' src-tauri/Cargo.lock)
    if [ "$lockedSwiftRs" != "${swiftRsVersion}" ]; then
      echo "Cargo.lock has swift-rs $lockedSwiftRs, swiftRsVersion is ${swiftRsVersion}" >&2
      exit 1
    fi
  '';

  postPatch = ''
    # Link against sherpa-onnx from nixpkgs instead of downloading prebuilt static libraries
    # in the build script. Every dependent must opt out of the default `static` feature, or
    # Cargo unifies both (block/berd#449).
    substituteInPlace src-tauri/Cargo.toml \
      --replace-fail 'berd-call = { path = "crates/berd-call", features = ["static"] }' \
        'berd-call = { path = "crates/berd-call", default-features = false, features = ["shared"] }'
    substituteInPlace src-tauri/crates/berd-call/Cargo.toml \
      --replace-fail 'default = ["static"]' 'default = []'

    # Tauri checks that every `externalBin` exists, with the target triple appended, at build
    # time. Upstream's release builds Goose from the commit in goose-backend.lock.json; this
    # package uses nixpkgs' goose-cli instead (Berd only needs `goose serve`, see GOOSE_BIN in
    # upstream's README), so Goose stays maintained in one place. Each Berd release's notes name
    # the goose commit it was built with (block/berd#456).
    mkdir -p src-tauri/binaries
    ln -s ${lib.getExe goose-cli} src-tauri/binaries/goosed-${rustTarget}

    # Test helpers the sandbox doesn't have at their FHS paths
    substituteInPlace src-tauri/crates/berd-call/src/host_session.rs \
      --replace-fail '"/bin/cat"' '"${lib.getExe' coreutils "cat"}"' \
      --replace-fail '"/bin/sleep"' '"${lib.getExe' coreutils "sleep"}"' \
      --replace-fail '"/usr/bin/true"' '"${lib.getExe' coreutils "true"}"'
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    # Catch (block/catch) is macOS-only; upstream's script stages its own stub on other platforms.
    bash scripts/prepare-catch-sidecar.sh ${rustTarget}
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Upstream's release downloads a prebuilt Catch (block/catch) for the global shortcut, at
    # the CATCH_VERSION its script pins; block-catch must be that version.
    expectedCatch=$(grep -m1 '^CATCH_VERSION=' scripts/prepare-catch-sidecar.sh | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
    if [ "$expectedCatch" != "${block-catch.version}" ]; then
      echo "Berd pins Catch $expectedCatch, block-catch is ${block-catch.version}" >&2
      exit 1
    fi
    ln -s ${lib.getExe block-catch} src-tauri/binaries/catch-${rustTarget}

    # Unless it runs from an Applications folder, Berd asks at start (until "Do not ask again") to
    # move itself into /Applications; accepting copies the bundle out of the Nix store, where
    # updates never reach it.
    # Skip the prompt as upstream does for debug builds; nix-darwin or Home Manager link the
    # app into an Applications folder. Build switch asked for in block/berd#457.
    substituteInPlace src-tauri/src/services/installer_media.rs \
      --replace-fail 'if cfg!(debug_assertions) {' 'if true {'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    cargo-tauri.hook
    nodejs_24
    pnpm
    pnpmConfigHook
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # build.rs compiles the AirPods bridge (a SwiftPM package) through swift-rs.
    swift
    swiftpm
    xcbuild
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    aws-lc
    # shared sherpa-onnx links against onnxruntime
    onnxruntime
    sherpa-onnx
    sqlite
    # sherpa-onnx-sys build dependency (zip -> zstd-sys); on Darwin it insists on pkg-config
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux (
    [
      # patchShebangs needs sh in the host inputs for the Catch stub (strictDeps)
      bashNonInteractive
      alsa-lib
      gtk3
      libsoup_3
      webkitgtk_4_1
      glib-networking
    ]
    ++ gstreamerPlugins
  );

  env = {
    SHERPA_ONNX_LIB_DIR = "${lib.getLib sherpa-onnx}/lib";
    # Renderer gates as in upstream's public builds (`just bundle`): no Block sign-in gate,
    # bring-your-own-key providers on.
    VITE_AUTH_GATE = "0";
    VITE_BYO_KEY_PROVIDERS = "1";
    VITE_APP_VERSION = finalAttrs.version;
    BERD_APP_VERSION = finalAttrs.version;
    # Updates come from nixpkgs. Without the release overlay (tauri.release.conf.json) there is
    # no updater public key, so the backend never registers the updater; this hides its UI.
    VITE_UPDATER_ENABLED = "false";
    # As in upstream's release: telemetry stays off until the user opts in (TELEMETRY.md).
    VITE_ENVIRONMENT = "production";
    # `pnpm build` type-checks the whole frontend; upstream's CI gives Node the same heap (ci.yml).
    NODE_OPTIONS = "--max-old-space-size=4096";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    # swift-rs asks this clang for its compiler-rt directory (default /usr/bin/clang).
    SWIFT_RS_CLANG = "${stdenv.cc}/bin/clang";
  };

  # cmake is only used by dependency build scripts
  dontUseCmakeConfigure = true;

  buildFeatures = [
    # The app-control server the bundled berdctl CLI talks to; on in upstream releases.
    "berdctl"
    # Don't download Node.js and install the Claude Code/Codex ACP bridges at startup. Agents
    # from nixpkgs on PATH (e.g. claude-agent-acp, codex-acp) work; the installers in Settings
    # stay available and run only when the user asks.
    "no-managed-acp-tools"
    # Don't offer to symlink berdctl into /usr/local/bin; it is in $out/bin.
    "no-bb-cli-install"
  ];

  preBuild = ''
    # The frontend imports the vendored @aaif/goose-sdk from its build output (upstream's
    # `just setup` builds it before `pnpm build`).
    pnpm --filter @aaif/goose-sdk build:ts

    (
      cd src-tauri
      cargo build --release --offline --frozen -j $NIX_BUILD_CORES --target ${rustTarget} \
        ${lib.concatMapStringsSep " " (crate: "-p ${crate}") sidecarCrates} \
        ${lib.optionalString stdenv.hostPlatform.isDarwin "--features berd-call/shared"}
    )
    for executable in ${toString sidecarCrates}; do
      install -Dm755 "src-tauri/target/${rustTarget}/release/$executable" \
        "src-tauri/binaries/$executable-${rustTarget}"
    done
  '';

  tauriBuildFlags = [ "--no-sign" ];

  # The telemetry tests build a reqwest client, which needs CA certificates even for the local
  # test gateway.
  nativeCheckInputs = [ cacert ];
  # The berdctl server tests listen on 127.0.0.1.
  __darwinAllowLocalNetworking = true;

  # The Rust test lanes of upstream's `just tauri-test`, which its CI runs on ubuntu-latest in
  # the dev profile, with the sidecars and resources left out of the Tauri config like there.
  # The frontend tests (`just test`) run on macOS only upstream.
  checkPhase = ''
    runHook preCheck

    export TAURI_CONFIG='{"bundle":{"externalBin":[],"resources":[]}}'
    (
      cd src-tauri
      for args in \
        "-p tauri-plugin-berdctl --features server${skipArgs berdctlPluginTestSkips}" \
        "-p berdctl${skipArgs berdctlTestSkips}" \
        "-p berd-call --features shared${skipArgs berdCallTestSkips}" \
        "--lib services::acp::goose_serve::tests::storage_identity_guard" \
        "--lib services::goose_config::tests" \
        "--lib commands::message_search::tests" \
        "--lib telemetry" \
        "--lib --features block-telemetry-enforced telemetry" \
        "--lib --features block-skill-discovery skill_marketplace"; do
        # sherpa-onnx-sys copies its libraries from the store, read-only, next to the test
        # binaries; a lane that rebuilds it with other features must be able to replace them.
        chmod -R u+w "$CARGO_TARGET_DIR"
        # shellcheck disable=SC2086 # word splitting is the point
        cargo test --offline --frozen -j $NIX_BUILD_CORES --target ${rustTarget} --no-fail-fast $args
      done
    )

    runHook postCheck
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    # The app finds its sidecars next to its own executable and its resources (distro/,
    # runtime-config.json, sounds) at ../lib/Berd relative to the executable's directory;
    # without that directory Tauri falls back to /usr/lib/Berd. Keep all of it together under
    # libexec, so $out/bin holds only `berd` and `berdctl` and not goosed, catch and
    # berd-monitor.
    mkdir -p $out/libexec/berd/bin
    mv $out/bin/* $out/libexec/berd/bin/
    mv $out/lib $out/libexec/berd/lib

    # Run the wrapper; upstream sets no category (block/berd#450).
    substituteInPlace $out/share/applications/Berd.desktop \
      --replace-fail 'Exec=Berd' 'Exec=berd' \
      --replace-fail 'Categories=' 'Categories=Development;Utility;'
  '';

  # Wrap only the app, not the sidecars; see postFixup. No SSL_CERT_FILE: Berd and goosed find
  # the system CA store, which includes certificates added with security.pki.
  dontWrapGApps = true;

  postFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      makeWrapper $out/libexec/berd/bin/Berd $out/bin/berd "''${gappsWrapperArgs[@]}"
      # berdctl talks to a running Berd; agents started by Berd get it via BERDCTL_BIN.
      ln -s ../libexec/berd/bin/berdctl $out/bin/berdctl
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p $out/bin
      # Not a symlink: Tauri refuses to start on macOS when current_exe() goes through one.
      makeWrapper $out/Applications/Berd.app/Contents/MacOS/Berd $out/bin/berd
      ln -s ../Applications/Berd.app/Contents/MacOS/berdctl $out/bin/berdctl
    '';

  passthru =
    let
      # Next to the executable, and Tauri's resource dir.
      layout =
        if stdenv.hostPlatform.isDarwin then
          {
            bin = "Applications/Berd.app/Contents/MacOS";
            resources = "Applications/Berd.app/Contents/Resources";
          }
        else
          {
            bin = "libexec/berd/bin";
            resources = "libexec/berd/lib/Berd";
          };
      bin = "${finalAttrs.finalPackage}/${layout.bin}";
      resources = "${finalAttrs.finalPackage}/${layout.resources}";
      acpInitialize = ''{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":1,"clientCapabilities":{}}}'';
    in
    {
      tests.sidecars = runCommand "berd-sidecars-test" { } ''
        # goose writes its logs under HOME even for --help.
        export HOME=$(mktemp -d)
        for executable in Berd goosed ${toString sidecarCrates} catch; do
          test -x ${bin}/$executable
        done
        test -f ${resources}/runtime-config.json
        # The updater registers only with a public key in the config, and release channels come
        # from this catalog; both are only in upstream's release overlay.
        if [ -e ${resources}/release-channels.json ]; then
          echo "release-channels.json is bundled: the updater would be active" >&2
          exit 1
        fi
        ${bin}/goosed serve --help | grep -q -- '--allowed-origin'
        ${finalAttrs.finalPackage}/bin/berdctl --help | grep -q 'Control the Berd desktop app'
        ${bin}/berd-monitor --help | grep -q 'Berd session'
        ${lib.optionalString stdenv.hostPlatform.isLinux ''
          # berd:// links open the app, with the link as its argument (%U from cargo-tauri 2.13.0,
          # https://github.com/tauri-apps/tauri/pull/15929).
          grep -q '^MimeType=x-scheme-handler/berd' ${finalAttrs.finalPackage}/share/applications/Berd.desktop
          grep -q '^Exec=berd %[uU]$' ${finalAttrs.finalPackage}/share/applications/Berd.desktop
        ''}
        touch $out
      '';

      # The bundled goosed is nixpkgs' goose-cli, not the commit Berd was built with: check that it
      # still starts the way Berd starts it (services/acp/goose_serve.rs) and speaks the ACP
      # version of Berd's client.
      tests.goose-acp =
        runCommand "berd-goose-acp-test"
          {
            nativeBuildInputs = [
              jq
              websocat
            ];
            __darwinAllowLocalNetworking = true;
          }
          ''
            export HOME=$(mktemp -d)
            port=$((20000 + RANDOM % 10000))
            GOOSE_SERVER__SECRET_KEY=secret ${bin}/goosed serve --enable-scheduler \
              --host 127.0.0.1 --port $port --allowed-origin http://tauri.localhost &
            goosePid=$!
            for _ in $(seq 300); do
              (exec 3<>/dev/tcp/127.0.0.1/$port) 2>/dev/null && break
              sleep 0.1
            done

            echo '${acpInitialize}' \
              | timeout 30 websocat -n1 "ws://127.0.0.1:$port/acp?token=secret" \
              | jq -e '.result.protocolVersion == 1 and .result.agentInfo.name == "goose"'
            if echo '${acpInitialize}' \
              | timeout 30 websocat -n1 "ws://127.0.0.1:$port/acp?token=wrong"; then
              echo "goose serve accepted a wrong token" >&2
              exit 1
            fi

            kill $goosePid
            touch $out
          '';

      updateScript = nix-update-script { };
    };

  meta = {
    description = "Desktop app for working with AI agents, built on Goose";
    homepage = "https://github.com/block/berd";
    changelog = "https://github.com/block/berd/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    mainProgram = "berd";
    maintainers = [ lib.maintainers.kleinbem ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
