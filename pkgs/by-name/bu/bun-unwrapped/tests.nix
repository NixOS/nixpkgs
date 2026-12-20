{
  lib,
  stdenv,
  runCommand,
  darwin,
  llvmPackages,
  gitMinimal,
  bootstrap,
  rustcWithLibSrc,
  cargo,
  bun-unwrapped,
}:

let
  inherit (bun-unwrapped) version src;
  inherit (stdenv.hostPlatform) isDarwin;
in
{
  rust-unit = stdenv.mkDerivation {
    pname = "bun-rust-unit-tests";
    inherit version src;
    inherit (bun-unwrapped) patches preBuild;

    __structuredAttrs = true;
    strictDeps = true;
    nativeBuildInputs = [
      bootstrap
      gitMinimal
      rustcWithLibSrc
      cargo
      llvmPackages.clang
      llvmPackages.llvm
      llvmPackages.lld
    ];
    env = {
      inherit (bun-unwrapped.env)
        GIT_SHA
        RUSTC_BOOTSTRAP
        NIX_RUSTFLAGS
        BUN_BUILD_PREFETCH_DIR
        BUN_NIX_BUILD_ABI
        BUN_TOOLCHAIN_LLVM
        BUN_TOOLCHAIN_RUST
        BUN_TOOLCHAIN_CARGO
        ;
    };

    dontConfigure = true;
    buildPhase = ''
      runHook preBuild

      bun scripts/build.ts --profile=release --canary=off --static-libatomic=off \
        --target=clone-lolhtml --target=clone-rust-argon2 -j"$NIX_BUILD_CORES"

      runHook postBuild
    '';

    doCheck = true;
    checkPhase = ''
      runHook preCheck

      export BUN_CODEGEN_DIR="$PWD/build/release/codegen"
      # Pool tests share drop counters with thread-local cleanup.
      CARGO_PROFILE_DEV_PANIC=unwind cargo test --offline --locked \
        -Zbuild-std --target ${stdenv.hostPlatform.rust.rustcTarget} \
        -p bun_collections --lib -j"$NIX_BUILD_CORES" -- --test-threads=1

      runHook postCheck
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      runHook postInstall
    '';
  };

  offline-runtime =
    runCommand "bun-offline-runtime-tests-${version}"
      {
        nativeBuildInputs = [ bun-unwrapped ] ++ lib.optional isDarwin darwin.DarwinTools;
      }
      ''
        cp -R ${src} source
        chmod -R u+w source
        cd source

        export HOME="$TMPDIR/home"
        export CI=1
        export BUN_ENABLE_CRASH_REPORTING=0
        mkdir -p "$HOME"

        # Nix's 64 MiB stack limit exceeds Bun's Mach-O stack. Match a macOS shell.
        ${lib.optionalString isDarwin ''
          ulimit -s 8192
        ''}

        # These upstream tests use built-in modules and checked-in fixtures only.
        bun test --expose-internals --isolate --bail --only-failures \
          test/js/bun/jsonl \
          test/js/bun/jsonc \
          test/js/bun/json5 \
          test/js/bun/toml \
          test/js/bun/yaml \
          test/js/bun/ini \
          test/js/bun/sqlite \
          test/js/bun/util/hash.test.js \
          test/js/bun/util/bun-cryptohasher.test.ts \
          test/js/node/buffer-utf16.test.ts \
          test/js/web/fetch/blob-cow.test.ts \
          test/js/web/url/url-wpt-constructor.test.ts

        touch "$out"
      '';
}
