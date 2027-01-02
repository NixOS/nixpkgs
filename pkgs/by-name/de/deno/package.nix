{
  stdenv,
  lib,
  callPackage,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  yq,
  protobuf,
  installShellFiles,
  makeBinaryWrapper,
  rust-bindgen,
  versionCheckHook,
  librusty_v8 ? callPackage ./rusty-v8 { },
  aws-lc,
  libffi,
  sqlite,
  pkg-config,
  zstd,
  lcms2,
  lld,
  vulkan-loader,
  writableTmpDirAsHomeHook,

  # Test deps
  curl,
  nodejs,
  git,
  python3,
  esbuild,
  runCommand,

  # self for passthru
  deno,
}:

let
  canExecute = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "deno";
  version = "2.9.10";

  __structuredAttrs = true;

  outputs = [
    "out"
    "denort"
    "libdenort"
  ];

  src = fetchFromGitHub {
    owner = "denoland";
    repo = "deno";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true; # required for tests
    hash = "sha256-F392u4Ijv3pQxXYYc2jFufMOeV7gubERjzc+MrzkIHU=";
  };

  cargoHash = "sha256-qJtK4HYh7w/ffhKnz4feRPunKWG+5psotPBM9v8u7/4=";

  patches = [
    ./patches/0002-tests-replace-hardcoded-paths.patch
    ./patches/0003-tests-linux-no-chown.patch
    ./patches/0004-tests-darwin-fixes.patch
  ];
  postPatch = ''
    # Use patched nixpkgs libffi in order to fix https://github.com/libffi/libffi/pull/857
    tomlq -ti '.workspace.dependencies.libffi = { "version": .workspace.dependencies.libffi, "features": ["system"] }' Cargo.toml
  '';

  buildInputs = [
    libffi
    sqlite
    zstd
    aws-lc
  ];

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    # for tomlq to adjust Cargo.toml
    yq
    # required by libz-ng-sys crate
    cmake
    # required to de-vendor zstd
    pkg-config
    # required by deno_kv crate
    protobuf
    installShellFiles
    makeBinaryWrapper
  ]
  # Failure invoking external bindgen! External bindgen command failed.
  ++ lib.optionals stdenv.hostPlatform.isLoongArch64 [ rust-bindgen ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ lld ];

  configureFlags = lib.optionals stdenv.cc.isClang [
    # This never worked with clang, but became a hard error recently: https://github.com/llvm/llvm-project/commit/3d5b610c864c8f5980eaa16c22b71ff1cf462fae
    "--disable-multi-os-directory"
  ];

  buildFlags = [ "--package=cli" ];

  # Disable the default feature `upgrade` (which controls the self-update subcommand and update checks)
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "v8"
  ];

  # work around "error: unknown warning group '-Wunused-but-set-parameter'"
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-unknown-warning-option";
  # The v8 package will try to download a `librusty_v8.a` release at build time to our read-only filesystem
  # To avoid this we pre-download the file and export it via RUSTY_V8_ARCHIVE
  env.RUSTY_V8_ARCHIVE = librusty_v8;
  # Workaround for riscv64 because it has no pre-generated bindings.
  env.RUSTY_V8_SRC_BINDING_PATH = librusty_v8.binding;

  # de-vendor SQLite
  env.LIBSQLITE3_SYS_USE_PKG_CONFIG = true;
  # de-vendor zstd
  env.ZSTD_SYS_USE_PKG_CONFIG = true;
  # de-vendor lcms2
  env.LCMS2_LIB_DIR = lib.makeLibraryPath [ lcms2 ];

  # The tests locate `test_server` and `deno` relative to the test binary, which
  # doesn't work with the new build directory layout of Cargo >= 1.100.
  env.__CARGO_TEMPORARY_BUILD_DIR_NEW_LAYOUT_OPT_OUT = "1";

  # Don't run checks on hydra as they've been observed to be flakey for us and
  # other distros CI: https://gitlab.alpinelinux.org/alpine/aports/-/blob/bec8b026686323b496365b825ad14fdf4473adf2/community/deno/APKBUILD#L79
  # We haven't reproduced it on local machines, could be related to doing other
  # builds simultaneously.
  # A build with tests (+ librusty_v8 tests) is included in `deno.passhtru.tests`
  doCheck = false;
  # check related config is left in the main package so if someone uses
  # `overrideAttrs` to always build with tests, it'll all work.
  preCheck =
    # Provide esbuild binary at `./third_party/prebuilt/` just like upstream:
    # https://github.com/denoland/deno_third_party/tree/master/prebuilt
    # https://github.com/denoland/deno/blob/main/tests/util/server/src/servers/npm_registry.rs#L402
    let
      platform =
        if stdenv.hostPlatform.isLinux then
          "linux64"
        else if stdenv.hostPlatform.isDarwin then
          "mac"
        else
          throw "Unsupported platform";
      arch =
        if stdenv.hostPlatform.isAarch64 then
          "aarch64"
        else if stdenv.hostPlatform.isx86_64 then
          "x64"
        else if stdenv.hostPlatform.isRiscV64 then
          "riscv64"
        else if stdenv.hostPlatform.isLoongArch64 then
          "loongarch64"
        else
          throw "Unsupported architecture";
    in
    ''
      mkdir -p ./third_party/prebuilt/${platform}
      cp ${lib.getExe esbuild} ./third_party/prebuilt/${platform}/esbuild-${arch}
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # Unset the env var defined by bintools-wrapper because it triggers Deno's sandbox protection in some tests.
      # ref: https://github.com/denoland/deno/pull/25271
      unset LD_DYLD_PATH
    '';

  cargoTestFlags = [
    "--lib" # unit tests
    "--test=integration_test"
    # Test targets not included here:
    # - node_compat: there are tons of network access in them and it's not trivial to skip test cases.
    # - specs: this target uses a custom test harness that doesn't implement the --skip flag.
    #   refs:
    #   - https://github.com/denoland/deno/blob/2212d7d814914e43f43dfd945ee24197f50fa6fa/tests/Cargo.toml#L25
    #   - https://github.com/denoland/file_test_runner/blob/9c78319a4e4c6180dde0e9e6c2751017176e65c9/src/collection/mod.rs#L49
  ];
  checkFlags = [
    # Internet access
    "--skip=check::ts_no_recheck_on_redirect"
    "--skip=js_unit_tests::quic_test"
    "--skip=js_unit_tests::net_test"
    "--skip=node_unit_tests::http_test"
    "--skip=node_unit_tests::http2_test"
    "--skip=node_unit_tests::net_test"
    "--skip=node_unit_tests::tls_test"
    "--skip=npm::lock_file_lock_write"
    "--skip=happy_eyeballs::tests::test_parallel_second_wins"

    # Use of /usr/bin
    "--skip=specs::permission::proc_self_fd"

    # Flaky
    "--skip=init::init_subcommand_serve"
    "--skip=serve::deno_serve_parallel"
    "--skip=js_unit_tests::stat_test" # timing-sensitive
    "--skip=repl::pty_complete_imports"
    "--skip=repl::pty_complete_expression"

    # Test hangs, needs investigation
    "--skip=repl::pty_complete_imports_no_panic_empty_specifier"

    # Use of VSOCK, might not be available on all platforms
    "--skip=js_unit_tests::serve_test"
    "--skip=js_unit_tests::fetch_test"

    # We disable the upgrade feature on purpose
    "--skip=upgrade::upgrade_prompt"
    "--skip=upgrade::upgrade_invalid_lockfile"

    # Wants to access /etc/group
    "--skip=node_unit_tests::process_test"

    # sqlite extension tests are in a separate Cargo crate and therefore are not handled by the nixpkgs Cargo tooling
    "--skip=sqlite_extension_test"

    # Needs deno in $PATH
    "--skip=tests::test_rebuild_async_stubs"

    # Causes SIGTRAP
    "--skip=external::tests::test_external_deref_after_take"

    # Breaks on rustc version mismatch
    "--skip=compile_tests::op2"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Expects specific shared libraries from macOS to be linked
    "--skip=shared_library_tests::macos_shared_libraries"

    # Darwin sandbox issues
    "--skip=watcher"
    "--skip=node_unit_tests::_fs_watch_test"
    "--skip=js_unit_tests::fs_events_test"
    "--skip=js_unit_tests::utime_test"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    # Wants to access /etc/resolv.conf: https://github.com/hickory-dns/hickory-dns/issues/2959
    "--skip=tests::test_userspace_resolver"
    # We don't have a tmp dir with sticky bit during build
    "--skip=util::temp::test::test_ensure_secure_temp_parent_rejects_non_sticky_writable_dir"
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
    curl
    nodejs
    git
    python3
  ];

  preInstall = ''
    # Delete generated shared libraries that aren't needed in the final package
    find ./target \
      \( -name "libswc_common${stdenv.hostPlatform.extensions.sharedLibrary}" -o \
      -name "libtest_ffi${stdenv.hostPlatform.extensions.sharedLibrary}" -o \
      -name "libtest_napi${stdenv.hostPlatform.extensions.sharedLibrary}" \) \
      -delete
  ''
  # Manually debug symbols. They break postInstall, which expects to delete anything other than `deno` in $out/bin.
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    rm -rf target/aarch64-apple-darwin/release/deno.dSYM
  '';

  postInstall = ''
    moveToOutput "bin/denort" "$denort"
    moveToOutput "lib/libdenort${stdenv.hostPlatform.extensions.sharedLibrary}" "$libdenort"

    # Remove non-essential binaries like test_server
    find $out/bin/* -not -name "deno" -delete

    # Do what `deno x --install-alias` would do (it doesn't work with Nix-packaged Deno)
    makeBinaryWrapper $out/bin/deno $out/bin/dx --add-flags "x"
  ''
  + lib.optionalString canExecute ''
    installShellCompletion --cmd deno \
      --bash <($out/bin/deno completions bash) \
      --fish <($out/bin/deno completions fish) \
      --zsh <($out/bin/deno completions zsh)
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} $out/bin/deno
  '';

  doInstallCheck = canExecute;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = ./update.sh;
    tests = (import ./tests { inherit deno runCommand lib; }) // {
      build-with-unit-tests = deno.overrideAttrs (fa: {
        # The tools test suite requires building the test server
        dontBuild = false;
        # Many tests depend on prebuilt binaries being present at `./third_party/prebuilt`.
        # We provide nixpkgs binaries for these for all platforms, but the test runner itself only handles
        # these four arch+platform combinations.
        doCheck =
          stdenv.hostPlatform.isDarwin
          || (stdenv.hostPlatform.isLinux && (stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isx86_64));
      });
      # Also include librusty_v8 tests
      librusty_v8-tests = librusty_v8.passthru.tests;
    };
    inherit librusty_v8;
  };

  meta = {
    homepage = "https://deno.com/";
    changelog = "https://github.com/denoland/deno/releases/tag/v${finalAttrs.version}";
    description = "Secure runtime for JavaScript and TypeScript";
    longDescription = ''
      Deno aims to be a productive and secure scripting environment for the modern programmer.
      Deno will always be distributed as a single executable.
      Given a URL to a Deno program, it is runnable with nothing more than the ~15 megabyte zipped executable.
      Deno explicitly takes on the role of both runtime and package manager.
      It uses a standard browser-compatible protocol for loading modules: URLs.
      Among other things, Deno is a great replacement for utility scripts that may have been historically written with
      bash or python.
    '';
    license = lib.licenses.mit;
    mainProgram = "deno";
    maintainers = with lib.maintainers; [
      jk
      ofalvai
      mynacol
      anish
    ];
    maxSilent = 14400; # 4h, double the default of 7200s; sometimes needed for x86_64-darwin on hydra
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "riscv64-linux"
      "loongarch64-linux"
      "aarch64-darwin"
    ];
  };
})
