{
  lib,
  fetchFromGitHub,
  rustPlatform,
  rustc,
  rust-bindgen,
  rustfmt,
  cargo,
  llvmPackages ? rustc.llvmPackages,
  pkg-config,
  stdenv,
  glib,
  glibc,
  icu,
  libffi,
  python3,
  gn,
  ninja,
  xcbuild,
  apple-sdk_15,
  symlinkJoin,
  deno,
}:
let
  toGn =
    v:
    if lib.isBool v then
      lib.boolToString v
    else if lib.isString v then
      ''"${lib.escape [ "\\" "\"" "$" ] v}"''
    else if lib.isList v then
      "[${lib.concatMapStringsSep "," toGn v}]"
    else
      toGn (toString v);

  mkGnFlags = lib.concatMapAttrsStringSep " " (k: v: "${k}=${toGn v}");

  rustToolchain = symlinkJoin {
    name = "rusty-v8-rust-toolchain";
    paths = [
      rustc
      rust-bindgen
      rustfmt
      cargo
      llvmPackages.libclang.lib
      # To provide about the same tools as the upstream rust toolchain, the following inputs are also needed.
      # But they are not actually needed, and to avoid unnecessary rebuilds, we are not adding them.
      #rustc-unwrapped
      #rust-analyzer
      #clippy
    ];
    /*
      postBuild = ''
        mkdir -p "$out/lib/rustlib/src/rust"
        cp -r '${rustPlatform.rustcSrc}'/* "$out/lib/rustlib/src/rust/"
        chmod u+w "$out/lib/rustlib/src/rust/library/"
        ln -s '${rustPlatform.rustVendorSrc}' "$out/lib/rustlib/src/rust/library/vendor"
      '';
    */
  };

  clangBasePath = symlinkJoin {
    name = "rusty-v8-llvm-toolchain";
    paths = [
      llvmPackages.clang-unwrapped.lib
      llvmPackages.clang
      llvmPackages.llvm
      llvmPackages.lld
    ];
    postBuild =
      if stdenv.targetPlatform.isDarwin then
        ''
          dir="$out/lib/clang/${lib.versions.major llvmPackages.clang.version}/lib/darwin/"
          mkdir -p "$dir"
          ln -s ${llvmPackages.compiler-rt}/lib/darwin/libclang_rt.osx* "$dir/libclang_rt.osx${stdenv.hostPlatform.extensions.staticLibrary}"
        ''
      else
        ''
          dir="$out/lib/clang/${lib.versions.major llvmPackages.clang.version}/lib/${stdenv.hostPlatform.config}/"
          mkdir -p "$dir"
          ln -s ${llvmPackages.compiler-rt}/lib/linux/libclang_rt.builtins-* "$dir/libclang_rt.builtins${stdenv.hostPlatform.extensions.staticLibrary}"
        '';
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rusty-v8";
  version = "158.0.0";

  src = fetchFromGitHub {
    owner = "denoland";
    repo = "rusty_v8";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-h+/FA+z/V83CGcBL0HQnEoIkuCYlrgfhjIyS4rIVMio=";
  };

  patches = [
    ./librusty_v8_no_downloads.patch
    ./llvm22.patch
    ./llvm23.patch
    ./gn_inputs_fix.patch
    ./c_additional_outputs.patch
  ]
  ++ lib.optionals stdenv.targetPlatform.isDarwin [
    ./librusty_v8-darwin-fix-__rust_no_alloc_shim_is_unstable_v2.patch
  ];

  cargoHash = "sha256-iADkX/Ot9LmMstOeLy+I20MnFw+QGIq9PydHSmiqWmE=";

  nativeBuildInputs = [
    llvmPackages.clang
    python3
    pkg-config
    llvmPackages.lld
  ]
  ++ lib.optionals stdenv.targetPlatform.isLinux [
    glibc
  ]
  ++ lib.optionals stdenv.targetPlatform.isDarwin [
    xcbuild
  ];
  buildInputs = [
    glib
    icu
    libffi
  ]
  ++ lib.optionals stdenv.targetPlatform.isDarwin [
    apple-sdk_15
  ];

  postPatch = ''
    ln -sv ${rustToolchain} third_party/rust-toolchain
  '';

  env = {
    V8_FROM_SOURCE = 1;
    PYTHON = "python3";
    NINJA = lib.getExe ninja;
    GN = lib.getExe gn;
    RUSTC_BOOTSTRAP = 1;
    EXTRA_GN_ARGS = mkGnFlags (
      {
        use_system_libffi = true;
        use_sysroot = false; # prevent download of debian sysroot
        rustc_version = rustc.version;
        rust_sysroot_absolute = rustToolchain;
        rust_bindgen_root = rustToolchain;
        added_rust_stdlib_libs = [
          "addr2line"
          "adler2"
          "gimli"
          "miniz_oxide"
        ]; # required for rustc backtrace support
        clang_version = lib.versions.major llvmPackages.clang.version;
        v8_metagen_libclang_so = "${lib.getLib llvmPackages.libclang}/lib/libclang${stdenv.hostPlatform.extensions.sharedLibrary}";
        v8_metagen_libclang_bindings_dir = "${llvmPackages.libclang.src}/clang/bindings/python";
      }
      // lib.optionalAttrs stdenv.targetPlatform.isDarwin {
        mac_deployment_target = stdenv.targetPlatform.darwinMinVersion;
        enable_lld_read_workers = false; # only available since lld 22, we still use 21
      }
    );
    LIBCLANG_PATH = lib.makeLibraryPath [ llvmPackages.libclang ];
    CLANG_BASE_PATH = clangBasePath;
  }
  // lib.optionalAttrs stdenv.targetPlatform.isLinux {
    # metagen parses with libclang directly, bypassing the cc-wrapper that adds the libc headers.
    # This re-adds the required headers.
    CPLUS_INCLUDE_PATH = "${lib.getDev glibc}/include";
  };

  buildFeatures = [ "simdutf" ];

  hardeningDisable = [
    # rusty-v8 has its own default hardening flags, which are "extensive" for release builds as long as `use_custom_libcxx` stays true.
    # Avoids many warnings about redefined macros (on build failures) and uses the upstream flag.
    "libcxxhardeningfast"
    # from Arch Linux: this uses malloc_usable_size, which is incompatible with fortification level 3
    # https://gitlab.archlinux.org/archlinux/packaging/packages/deno/-/blob/cd9bdf9e67381da413142413646bd8648807510a/PKGBUILD#L49
    "fortify3"
  ];

  # Don't run checks on hydra as they've been observed to be flakey for us and
  # other distros CI: https://gitlab.alpinelinux.org/alpine/aports/-/blob/bec8b026686323b496365b825ad14fdf4473adf2/community/deno/APKBUILD#L79
  # We haven't reproduced it on local machines, could be related to doing other
  # builds simultaneously.
  # A build with tests is included as part of `deno.passhtru.tests` via `librusty_v8.passthru.tests`
  doCheck = false;
  # Check related config is left in the main package so if someone uses
  # `overrideAttrs` to always build with tests, it'll all work.
  checkFlags = [
    # These tests probably fail due to a more recent rustc version (upstream: 1.89.0, here: 1.93.0)
    "--skip=ui"
    "--skip=scope"
  ];

  outputs = [
    "out"
    "binding"
  ];

  installPhase = ''
    runHook preInstall

    cp target/*/release/build/gn_out/obj/librusty_v8${stdenv.hostPlatform.extensions.staticLibrary} $out
    # workaround for riscv64 because has no pre-generated bindings.
    cp target/*/release/build/gn_out/src_binding.rs $binding

    runHook postInstall
  '';

  passthru = {
    tests = {
      build-with-unit-tests = deno.passthru.librusty_v8.overrideAttrs (fa: {
        doCheck = true;
      });
    };
  };

  requiredSystemFeatures = [ "big-parallel" ];

  meta = {
    description = "Rust bindings for the V8 JavaScript engine";
    homepage = "https://github.com/denoland/rusty_v8";
    license = lib.licenses.mit;
    maintainers = deno.meta.maintainers;
    maxSilent = 14400; # 4h, double the default of 7200s; sometimes needed for x86_64-darwin on hydra
    platforms = deno.meta.platforms;
  };
})
