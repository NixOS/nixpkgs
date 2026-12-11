{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,

  # build deps
  cargo-deny,
  cmake,
  dbus,
  git,
  gnumake,
  llvm,
  llvmPackages,
  m4,
  makeWrapper,
  perl,
  pkg-config,
  python311,
  taplo,
  uv,
  which,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  writableTmpDirAsHomeHook,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  writableTmpDirAsHomeHook,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  yasm,

  # runtime deps
  aws-lc,
  fontconfig,
  freetype,
  gst_all_1,
<<<<<<< HEAD
<<<<<<< HEAD
  harfbuzz,
=======
<<<<<<< HEAD
  harfbuzz,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  harfbuzz,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  libGL,
  libunwind,
  libxkbcommon,
  udev,
  vulkan-loader,
  wayland,
  libxrandr,
  libxi,
  libxcursor,
  libx11,
  libxcb,
  rust-jemalloc-sys,
  sqlite,
  zlib,
  zstd,

  # tests
  nixosTests,
}:

let
  # match .python-version
  customPython = python311.withPackages (
    ps: with ps; [
      markupsafe
      packaging
      pygments
    ]
  );
  runtimePaths = lib.makeLibraryPath (
    lib.optionals (stdenv.hostPlatform.isLinux) [
      libxcursor
      libxrandr
      libxi
      libxkbcommon
      vulkan-loader
      wayland
      libGL
    ]
  );
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "servo";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.8.0";
=======
<<<<<<< HEAD
  version = "0.8.0";
=======
  version = "0.9.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.9.0";
=======
  version = "0.8.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "servo";
    repo = "servo";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ZoYk5aXHuYSxXjeRfqugMeLSP1vcqm/fNqY67wJSWqI=";
=======
<<<<<<< HEAD
    hash = "sha256-ZoYk5aXHuYSxXjeRfqugMeLSP1vcqm/fNqY67wJSWqI=";
=======
    hash = "sha256-kDjJcAWQqTle/lBoZwNAjg+q1ack1NlJLdwPuUeTucU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kDjJcAWQqTle/lBoZwNAjg+q1ack1NlJLdwPuUeTucU=";
=======
    hash = "sha256-ZoYk5aXHuYSxXjeRfqugMeLSP1vcqm/fNqY67wJSWqI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Breaks reproducibility depending on whether the picked commit
    # has other ref-names or not, which may change over time, i.e. with
    # "ref-names: HEAD -> main" as long this commit is the branch HEAD
    # and "ref-names:" when it is not anymore.
    postFetch = ''
      rm $out/tests/wpt/tests/tools/third_party/attrs/.git_archival.txt
    '';
  };

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-jkRafwC8BLJ/H9Rx3y0kvocf2MM0oKz6xNhyAdPSBgg=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-jkRafwC8BLJ/H9Rx3y0kvocf2MM0oKz6xNhyAdPSBgg=";
=======
  cargoHash = "sha256-LrtUGdDrO10t2+puY/EiZ687iADXjavKxFQstRNF7RU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-LrtUGdDrO10t2+puY/EiZ687iADXjavKxFQstRNF7RU=";
=======
  cargoHash = "sha256-jkRafwC8BLJ/H9Rx3y0kvocf2MM0oKz6xNhyAdPSBgg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  postPatch = ''
    # The mozjs crates all use cbindgen with `cargo metadata` invocations,
    # which looks up the nearest cargo config.
    # In our case, that's $cargoDepsCopy/.cargo/config.toml, which is the
    # template of the config cargo-setup-hook creates in the build directory.
    # The easiest workaround is to copy the final config back into $cargoDepsCopy,
    # so `cargo metadata` invoked inside the mozjs crates finds the correct vendor path.
    cp .cargo/config.toml $cargoDepsCopy/.cargo/config.toml
    # We also need to make sure that `cargo metadata` knows what versions each of the
    # mozjs crates' dependencies resolve to in our dependency cache, which can be achieved
    # by copying our lockfile into the mozjs crate directories.
    for mozjs_dir in $cargoDepsCopy/*/mozjs_*/; do
      cp Cargo.lock $mozjs_dir
    done
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # The nix cc wrapper prints a warning to stderr when it receives a `--target`
    # that differs from its default one.
    # cc-rs probes whether a flag is supported by compiling a test file and
    # treats any stderr output as unsupported, so every `flag_if_supported`
    # flag is silently dropped, including `-fno-rtti` for mozjs-sys jsglue:
    # https://github.com/servo/mozjs/blob/de3c7bdc1178274c31bedccf60ae04a3ff5c0619/mozjs-sys/build.rs#L572
    # https://github.com/rust-lang/cc-rs/blob/c619f08c5f270c3f153fd3bce20540d2422d1356/src/lib.rs#L1748
    # Compiling jsglue with RTTI while SpiderMonkey is built without results
    # in a linker error.
    substituteInPlace $cargoDepsCopy/*/cc-1.*/src/lib.rs \
      --replace-fail '"--target={clang_target}"' '"--target=${stdenv.hostPlatform.config}"'
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # set `HOME` to a temp dir for write access
  # Fix invalid option errors during linking (https://github.com/mozilla/nixpkgs-mozilla/commit/c72ff151a3e25f14182569679ed4cd22ef352328)
  preConfigure = ''
    export HOME=$TMPDIR
<<<<<<< HEAD
=======
=======
  # Fix invalid option errors during linking (https://github.com/mozilla/nixpkgs-mozilla/commit/c72ff151a3e25f14182569679ed4cd22ef352328)
  preConfigure = ''
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # Fix invalid option errors during linking (https://github.com/mozilla/nixpkgs-mozilla/commit/c72ff151a3e25f14182569679ed4cd22ef352328)
  preConfigure = ''
=======
  # set `HOME` to a temp dir for write access
  # Fix invalid option errors during linking (https://github.com/mozilla/nixpkgs-mozilla/commit/c72ff151a3e25f14182569679ed4cd22ef352328)
  preConfigure = ''
    export HOME=$TMPDIR
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    unset AS
  '';

  nativeBuildInputs = [
    cargo-deny
    cmake
    customPython
    dbus
    git
    gnumake
    llvm
    llvmPackages.libstdcxxClang
    m4
    makeWrapper
    perl
    pkg-config
    rustPlatform.bindgenHook
    taplo
    uv
    which
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    writableTmpDirAsHomeHook
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    writableTmpDirAsHomeHook
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    yasm
  ];

  buildInputs = [
    aws-lc
    fontconfig
    freetype
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
<<<<<<< HEAD
<<<<<<< HEAD
    harfbuzz
=======
<<<<<<< HEAD
    harfbuzz
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    harfbuzz
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    libunwind
    libGL
    rust-jemalloc-sys
    sqlite
    zlib
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland
    libx11
    libxcb
    udev
    vulkan-loader
  ];

  env = {
    UV_PYTHON = customPython.interpreter;

    NIX_CFLAGS_COMPILE = toString (
      [
        # mozjs-sys fails with:
        #  cc1plus: error: '-Wformat-security' ignored without '-Wformat'
        "-Wno-error=format-security"
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        "-I${lib.getInclude stdenv.cc.libcxx}/include/c++/v1"
      ]
    );
  };

  # copy resources into `$out` to be used during runtime
  postFixup = ''
    mkdir -p $out/resources
    cp -r ./resources $out/
  ''
  # link runtime libraries
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/servoshell \
      --prefix LD_LIBRARY_PATH : ${runtimePaths}
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) servo; };
  };

  meta = {
    changelog = "https://github.com/servo/servo/releases/tag/${finalAttrs.src.tag}";
    description = "Embeddable, independent, memory-safe, modular, parallel web rendering engine";
    homepage = "https://servo.org";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      niklaskorz
    ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "servoshell";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
