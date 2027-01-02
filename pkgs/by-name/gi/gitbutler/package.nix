{
  lib,
  stdenv,
  aws-lc,
  cacert,
  cargo-tauri,
  cmake,
  curl,
  desktop-file-utils,
  fetchFromGitHub,
  git,
  glib-networking,
  openssh,
  jq,
  libgit2,
  makeBinaryWrapper,
  moreutils,
  nix-update-script,
  nodejs_24,
  nodejs-slim_24,
  oniguruma,
  openssl,
  patchelf,
  pkg-config,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_10,
  rust,
  rustPlatform,
  sqlite,
  turbo,
  webkitgtk_4_1,
  wrapGAppsHook4,
  dart-sass,
}:
let
  # apps/web declares `engines.node = "24.x"`, but the default `nodejs` in
  # nixpkgs is 26.x, and `pnpm install` then fails with
  # ERR_PNPM_UNSUPPORTED_ENGINE. Pin the Node used at build time to 24:
  # `pnpm.nodejs-slim` determines the Node version that runs pnpm inside
  # `fetchPnpmDeps`, while `nodejs_24` is used for the frontend build itself.
  pnpm = pnpm_10.override { nodejs-slim = nodejs-slim_24; };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gitbutler";
  version = "0.23.8";

  src = fetchFromGitHub {
    owner = "gitbutlerapp";
    repo = "gitbutler";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-PeoI6FGNqvFTC5b3pklzNG9gvl+hp9lYPfVeeIXrD5U=";
  };

  # Let Tauri know what version we're building and deactivate the built-in updater
  # Note: .bundle.externalBin doesn't include `"but"` at the moment
  #       as that'd require more build adjustments
  postPatch = ''
    tauriConfRelease="crates/gitbutler-tauri/tauri.conf.release.json"
    jq '.
        | (.version = "${finalAttrs.version}")
        | (.bundle.createUpdaterArtifacts = false)
        | (.bundle.externalBin = ["gitbutler-git-askpass"])
      ' "$tauriConfRelease" | sponge "$tauriConfRelease"

    substituteInPlace apps/desktop/src/lib/backend/tauri.ts \
      --replace-fail 'checkUpdate = tauriCheck;' 'checkUpdate = () => null;'

    # Test-generated installers keep a portable /usr/bin/env shebang, but
    # the Nix build sandbox has no /usr/bin/env. Invoke them through bash.
    substituteInPlace crates/but-debug/tests/debug/dump.rs \
      --replace-fail 'Command::new(&installer)' 'Command::new("bash").arg(&installer)'

    # gix-testtools executes these fixtures directly in the build sandbox.
    mapfile -d "" fixtureScripts < <(find crates -path '*/tests/fixtures/*' -name '*.sh' -print0)
    patchShebangs "''${fixtureScripts[@]}"
  '';

  cargoHash = "sha256-OcehwfEaYKnFPvSW/WN4BCBsWjdeYw79BG1rEaKEeqI=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 4;
    hash = "sha256-MMZDDjcT8D04jxXhQ7HsI7sQor7vhp4FuJBZ6MRBAs0=";
  };

  nativeBuildInputs = [
    cacert # Required by turbo
    cargo-tauri.hook
    cmake # Required by `zlib-sys` crate
    desktop-file-utils
    jq
    moreutils
    nodejs_24
    patchelf
    pkg-config
    pnpmConfigHook
    pnpm
    turbo
    wrapGAppsHook4
    dart-sass
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin makeBinaryWrapper;

  buildInputs = [
    aws-lc
    (libgit2.override { withExperimentalSha256 = true; })
    oniguruma
    openssl
    sqlite
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin curl
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    webkitgtk_4_1
  ];

  tauriBuildFlags = [
    "--config"
    "crates/gitbutler-tauri/tauri.conf.release.json"
  ];

  nativeCheckInputs = [
    git
    openssh
  ];

  cargoTestFlags = [
    "--workspace"
  ]
  # Exclude these workspace crates from testing
  ++ lib.concatMap (crate: [ "--exclude=${crate}" ]) [
    # The experimental GPUI frontend: `but-gpui` hard-enables `but-tty`'s
    # `terminal` feature, whose `libghostty-vt` vendored build runs Zig and
    # downloads a Ghostty source tarball at build time, which cannot work in
    # the sandbox. `but-gpui` is an optional dependency of `gitbutler-tauri`,
    # so the build itself never needs it.
    "but-gpui"
    "but-ui-gpui"
    "but-tty"
  ]
  ++ [
    "--"
  ]
  # Skip these specific tests
  ++ lib.concatMap (test: [ "--skip=${test}" ]) [
    # These tests try connecting to a local address (192.0.2.1) and expect the
    # connection to fail in a certain way. When run on macOS with a network
    # sandbox (?) these tests fail while preparing the socket.
    # https://github.com/NixOS/nixpkgs/pull/473706#issuecomment-3734337124
    "test_is_network_error"
    # assertion `left == right` failed: GIT_EDITOR should take precedence if git is executed correctly
    #  left: "vi"
    # right: "from-GIT_EDITOR"
    "git_editor_takes_precedence"
    # FLAKY (try again): child exited unsuccessfully: ExitStatus(unix_wait_status(10752))
    "migrations_in_parallel_with_processes"
    # FLAKY: Broken pipe (os error 32) - hook script doesn't consume stdin, races with writer
    "pre_push_ignores_husky_core_hooks_path_when_disabled"
    # Archive at 'tests/fixtures/generated-archives/[...].tar' not found [..] Error: No such file or directory (os error 2)
    "merge_first_branch_into_gb_local_and_verify_rebase"
    "json_output_with_dangling_commits"
    "two_dangling_commits_different_branches"
    "new_from_project_handle_uses_repo_gitdir"
    "new_from_project_handle_keeps_repo_cached"
    # darwin: Error: timeout waiting for matching event
    "track_directory_changes_after_rename"
    # Git's graph rendering differs from the expected snapshot.
    "init::with_workspace::remote_trailing_local_stack"
    # TUI snapshots depend on the system's desktop file associations.
    "command::legacy::status::tui::tests::open_tests::"
    # These tests require builtin programs gated on debug_assertions.
    "command::open::"
  ];

  env = {
    # Make sure `crates/gitbutler-tauri/inject-git-binaries.sh` can find our
    # target dir
    # https://github.com/gitbutlerapp/gitbutler/blob/56b64d778042d0e93fa362f808c35a7f095ab1d1/crates/gitbutler-tauri/inject-git-binaries.sh#L10C10-L10C26
    TRIPLE_OVERRIDE = rust.envVars.rustHostPlatformSpec;

    # `fetchPnpmDeps` and `pnpmConfigHook` use a specific version of pnpm, not upstream's
    COREPACK_ENABLE_STRICT = 0;

    # task tracing requires Tokio to be built with RUSTFLAGS="--cfg tokio_unstable"
    RUSTFLAGS = "--cfg tokio_unstable";

    TUBRO_BINARY_PATH = lib.getExe turbo;
    TURBO_TELEMETRY_DISABLED = 1;
  };

  preBuild = ''
    # Upstream declares a `devEngines.runtime` of Node 24.24.0, so pnpm
    # installs the official nodejs.org binary as a `node@runtime` package and
    # wires `node_modules/.bin/node` to it. That binary expects /lib64's
    # dynamic loader and has no rpath, which doesn't work in the build
    # sandbox. Patch it to use stdenv's interpreter and library paths.
    runtimeNode=$(echo node_modules/.pnpm/node@runtime+*/node_modules/node/bin/node)
    patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" "$runtimeNode"
    patchelf --set-rpath "${stdenv.cc.cc.lib}/lib:$(cat $NIX_CC/nix-support/orig-libc)/lib" "$runtimeNode"

    # force the sass npm dependency to use our own sass binary instead of the bundled one
    substituteInPlace node_modules/.pnpm/sass-embedded@*/node_modules/sass-embedded/dist/lib/src/compiler-path.js \
      --replace-fail 'compilerCommand = (() => {' 'compilerCommand = (() => { return ["${lib.getExe dart-sass}"];'

    turbo run --filter @gitbutler/svelte-comment-injector build
    pnpm build:desktop -- --mode production
  '';

  postInstall =
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      makeBinaryWrapper $out/Applications/GitButler.app/Contents/MacOS/gitbutler-tauri $out/bin/gitbutler-tauri
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      desktop-file-edit \
        --set-comment "A Git client for simultaneous branches on top of your existing workflow." \
        --set-key="Keywords" --set-value="git;" \
        --set-key="StartupWMClass" --set-value="GitButler" \
        $out/share/applications/GitButler.desktop
    '';

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "release/(.*)"
      ];
    };
  };

  meta = {
    description = "Git client for simultaneous branches on top of your existing workflow";
    homepage = "https://gitbutler.com";
    changelog = "https://github.com/gitbutlerapp/gitbutler/releases/tag/release/${finalAttrs.version}";
    license = lib.licenses.fsl11Mit;
    maintainers = with lib.maintainers; [
      getchoo
      techknowlogick
    ];
    mainProgram = "gitbutler-tauri";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
