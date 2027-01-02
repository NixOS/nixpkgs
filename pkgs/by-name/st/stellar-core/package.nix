{
  autoconf,
  automake,
  bison,
  cargo,
  fetchFromGitHub,
  fetchpatch2,
  flex,
  gitMinimal,
  jq,
  lib,
  libpq,
  libtool,
  libunwind,
  perl,
  pkg-config,
  runCommand,
  rustc,
  rustPlatform,
  stdenv,
}:

let
  cxxbridge-cmd = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "cxxbridge-cmd";
    version = "1.0.97";

    src = fetchFromGitHub {
      owner = "dtolnay";
      repo = "cxx";
      tag = finalAttrs.version;
      hash = "sha256-Zvu+OYCfBZVQZCNoOG2bDFsz48NnbVH0q4q+CPth+0E=";
    };

    cargoLock.lockFile = ./Cargo.lock;

    postPatch = ''
      cp ${finalAttrs.cargoDeps.lockFile} Cargo.lock
    '';

    cargoBuildFlags = [
      "--package"
      "cxxbridge-cmd"
    ];

    meta.mainProgram = "cxxbridge";
  });
in

stdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;

  pname = "stellar-core";
  version = "30.0.0";

  src = fetchFromGitHub {
    owner = "stellar";
    repo = "stellar-core";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yVaZVjCR/jm7dm4ldjicUSq4nOheVY3WepjViAbjPMY=";
    fetchSubmodules = true;
  };

  cargoDeps =
    let
      sorobanProtocolHashes = {
        p21 = "sha256-cUhi2YennW+tukwf0woP69bqf1ZMsQ4JDeNqpk0jYjg=";
        p22 = "sha256-5mNAblS3TYXu5a1ThmIdbKC9hUg/3F8vUPvFex3G58U=";
        p23 = "sha256-l1nqc4qrqWV8aKOd9NFUaOLw1Mags2znjbQixU5H3+Y=";
        p24 = "sha256-P+Q8SNcuFX6diBYqGpkOwHtplK4y4PZxB+gj6MnpYDs=";
        p25 = "sha256-9NhnB3bDQI1FLmr0zTYTjEYl8V8KteWbMefWObLDB/A=";
        p26 = "sha256-OxkiWTzNtmYxB64OtLUwghAkcT//SnMZVfUXynFg2Bg=";
        p27 = "sha256-KcsyPBJLUOwRAtp95IYFiZZNMi1xWmYW7XXG+bMucmY=";
        p28 = "sha256-SGA69mE0VZSumZKOBcZqvzYtZRkFVSIMHFI5R9xcTWE=";
        p29 = "sha256-O3WVmx0Ty04eOF6txTSYIj3VLxJS7BFDCYH54mAKtVY=";
        p30 = "sha256-KoBgiIiZSR3E198ScGG1wekodabNWNKHi/1MgNWdw9w=";
      };
      mainCargoDeps = rustPlatform.fetchCargoVendor {
        inherit (finalAttrs) src;
        hash = "sha256-B3UhPnfND9b1r6mOy2QydPFUky0l5BSj6v88gx3TNIw=";
      };
      sorobanCargoDeps = lib.mapAttrs (
        protocol: hash:
        rustPlatform.fetchCargoVendor {
          pname = "stellar-core-${protocol}";
          inherit (finalAttrs) version src;
          cargoRoot = "src/rust/soroban/${protocol}";
          inherit hash;
        }
      ) sorobanProtocolHashes;
    in
    runCommand "stellar-core-${finalAttrs.version}-cargo-vendor-dir"
      {
        vendors = [ mainCargoDeps ] ++ lib.attrValues sorobanCargoDeps;
        passthru = {
          inherit sorobanProtocolHashes mainCargoDeps sorobanCargoDeps;
        };
      }
      ''
        # The root lockfile covers all Git sources. Soroban only adds crates.io versions.
        mkdir -p "$out/source-registry-0"
        ln -s ${mainCargoDeps}/{.cargo,Cargo.lock,source-git-*} "$out"
        for vendor in $vendors; do
          ln -sft "$out/source-registry-0" "$vendor"/source-registry-0/*
        done
      '';

  postPatch = ''
    # Include integer types explicitly instead of relying on transitive standard
    # library includes, some of which were removed in GCC 16.
    substituteInPlace \
      lib/libmedida/src/medida/stats/snapshot.h \
      src/invariant/test/InvariantTestUtils.h \
      src/util/xdrquery/XDRQueryEval.h \
      --replace-fail '#include <memory>' $'#include <cstdint>\n#include <memory>'
    substituteInPlace src/util/DebugMetaUtils.h \
      --replace-fail '#include <filesystem>' $'#include <cstdint>\n#include <filesystem>'

    # ethnum <= 1.5.2 fails on rustc 1.97+ (TryFromIntError is no longer ZST).
    # Protocols p21-p26 pin ethnum 1.5.0 in Cargo.lock / dep-tree expects, so keep
    # that version and apply the upstream 1.5.3 source fix in the vendored crate.
    # https://github.com/nlordell/ethnum-rs/pull/58
    patch -p1 -d "$cargoDepsCopy/source-registry-0/ethnum-1.5.0" < ${
      fetchpatch2 {
        name = "ethnum-1.5.0-rustc-1.97.patch";
        url = "https://github.com/nlordell/ethnum-rs/commit/87e3457c095c98fcac554548ee80f56e0cfb80ae.patch?full_index=1";
        hash = "sha256-xG3RQg2vF+XW9IiYWaNyOF39WipSeoZGrygsOJ3XgIs=";
      }
    }

    # crate-git-revision reads the locked Git commit from each vendored crate.
    cargo metadata --frozen --all-features --format-version 1 |
      jq -er '.packages[] | select(.source // "" | startswith("git+")) |
        [.manifest_path, (.source | split("#") | last)] | @tsv' |
      while IFS=$'\t' read -r manifest rev; do
        printf '{"git":{"sha1":"%s"}}\n' "$rev" > "''${manifest%/Cargo.toml}/.cargo_vcs_info.json"
      done

    # soroban-synth-wasm opens ../soroban-env-common/env.json at compile time.
    for crate in "$cargoDepsCopy"/source-git-*/soroban-env-common-*; do
      ln -s "$(basename "$crate")" "$(dirname "$crate")/soroban-env-common"
    done
  '';

  strictDeps = true;

  nativeBuildInputs = [
    automake
    autoconf
    bison
    cargo
    flex
    gitMinimal
    jq
    libtool
    perl
    pkg-config
    rustc
    rustPlatform.cargoSetupHook
  ];

  buildInputs = [
    libpq
    libunwind
  ];

  enableParallelBuilding = true;

  # Build the large Rust crate separately to avoid its peak memory use
  # overlapping with parallel C++ compilation. On aarch64, the release
  # profile's fat LTO and single codegen unit also exceed typical builder limits.
  preBuild =
    lib.optionalString stdenv.hostPlatform.isAarch64 ''
      export CARGO_PROFILE_RELEASE_LTO=off
      export CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16
    ''
    + ''
      make -C src -j"$NIX_BUILD_CORES" ../target/release/librust_stellar_core.a
    '';

  doCheck = true;
  # The standalone consensus test binds to localhost.
  __darwinAllowLocalNetworking = true;

  preConfigure = ''
    # The source has no Git metadata. Supply the version and skip the submodule stamps.
    # Cargo 1.100 gives each dependency its own output directory. Expand the glob
    # in the shell to keep Make's command line below the argument size limit.
    substituteInPlace src/Makefile.am \
      --replace-fail '$$vers' 'stellar-core ${finalAttrs.version}' \
      --replace-fail ' $(ALL_SOROBAN_GIT_STATE_STAMPS)' "" \
      --replace-fail '$(call soroban_depend_flag,$(proto))' \
        '$$(printf -- "-Ldependency=%s " $(call soroban_lib_dir,$(proto))/build/*/*/out)' \
      --replace-fail 'CARGO=cargo +$(RUST_TOOLCHAIN_CHANNEL)' 'CARGO=cargo' \
      --replace-fail \
        'RUSTC_WRAPPER="$(RUSTC_WRAPPER)" CARGO_HTTP_MULTIPLEXING=false $(CARGO) install --force --locked --root $(RUST_BUILD_DIR) cxxbridge-cmd --version 1.0.68' \
        'install -Dm755 ${lib.getExe cxxbridge-cmd} $(RUST_CXXBRIDGE)'
    patchShebangs hash-xdrs.sh src/test

    # Everything needs to be staged in git because the build uses
    # `git ls-files` to search for source files to compile.
    git init
    git add .

    ./autogen.sh
  '';

  checkPhase = ''
    runHook preCheck

    # The full upstream test suite is too heavy for a default package check.
    # Keep this focused on a basic consensus smoke test.
    ./src/stellar-core test --ll fatal -w NoTests -a -r simple --disable-dots "standalone"

    runHook postCheck
  '';

  passthru = {
    updateScript = ./update.sh;
  };

  meta = {
    description = "Reference peer-to-peer agent that manages the Stellar network";
    longDescription = ''
      Stellar-core is a replicated state machine that maintains a local copy of
      the Stellar cryptographic ledger and processes transactions against it in
      consensus with a set of peers. It implements the Stellar Consensus
      Protocol, a federated consensus protocol.
    '';
    homepage = "https://www.stellar.org/";
    changelog = "https://github.com/stellar/stellar-core/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = with lib.platforms; linux ++ darwin;
    mainProgram = "stellar-core";
  };
})
