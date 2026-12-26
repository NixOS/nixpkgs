{
  stdenv,
  lib,
  fetchpatch,
  fetchurl,
  zstd,
  fetchFromGitHub,
  fetchFromGitiles,
  fetchNpmDeps,
  fetchzip,
  rustPlatform,
  buildGoModule,
  buildPackages,
  pkgsBuildBuild,
  # Channel data:
  upstream-info,
  # Helper functions:
  chromiumVersionAtLeast,
  versionRange,

  # Native build inputs:
  ninja,
  bashInteractive,
  go,
  cargo,
  pkg-config,
  python3,
  perl,
  nodejs,
  npmHooks,
  which,
  libuuid,
  overrideCC,
  # postPatch:
  pkgsBuildHost,
  # configurePhase:
  gnChromium,
  symlinkJoin,

  # Build inputs:
  openssl,
  libpng,
  bzip2,
  flac,
  speex,
  libopus,
  libevent,
  expat,
  libjpeg,
  snappy,
  libcap,
  minizip,
  libwebp,
  libusb1,
  re2,
  ffmpeg,
  libxslt,
  libxml2,
  nasm,
  nspr,
  nss,
  util-linux,
  alsa-lib,
  bison,
  gperf,
  libkrb5,
  glib,
  gtk3,
  dbus-glib,
  libxscrnsaver,
  libxcursor,
  libxtst,
  libxshmfence,
  libGLU,
  libGL,
  dri-pkgconfig-stub,
  libgbm,
  pciutils,
  protobuf,
  speechd-minimal,
  libxdamage,
  at-spi2-core,
  pipewire,
  libva,
  libdrm,
  wayland,
  libxkbcommon, # Ozone
  curl,
  libffi,
  libepoxy,
  libevdev,
  # postPatch:
  glibc, # gconv + locale
  # postFixup:
  vulkan-loader,

  # Package customization:
  cupsSupport ? true,
  cups ? null,
  proprietaryCodecs ? true,
  libpulseaudio ? null,
  ungoogled ? false,
  ungoogled-chromium,
  # Optional dependencies:
  libgcrypt ? null, # cupsSupport
  systemdSupport ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  systemdLibs,
}:

buildFun:

let
  python3WithPackages = python3.pythonOnBuildForHost.withPackages (
    ps: with ps; [
      ply
      jinja2
      setuptools
    ]
  );

  # The additional attributes for creating derivations based on the chromium
  # source tree.
  extraAttrs = buildFun base;

  githubPatch =
    {
      commit,
      hash,
      revert ? false,
      excludes ? [ ],
    }:
    fetchpatch {
      url = "https://github.com/chromium/chromium/commit/${commit}.patch";
      inherit hash revert excludes;
    };

  mkGnFlags =
    let
      # Serialize Nix types into GN types according to this document:
      # https://source.chromium.org/gn/gn/+/master:docs/language.md
      mkGnString = value: "\"${lib.escape [ "\"" "$" "\\" ] value}\"";
      sanitize =
        value:
        if value == true then
          "true"
        else if value == false then
          "false"
        else if lib.isList value then
          "[${lib.concatMapStringsSep ", " sanitize value}]"
        else if lib.isInt value then
          toString value
        else if lib.isString value then
          mkGnString value
        else
          throw "Unsupported type for GN value `${value}'.";
      toFlag = key: value: "${key}=${sanitize value}";
    in
    attrs: lib.concatStringsSep " " (lib.attrValues (lib.mapAttrs toFlag attrs));

  # Our libxslt is vulnerable to [CVE-2026-125350] (zero-day) and other CVEs the vendored
  # version in chromium carries [patches] for. Exclude electron for now to spare us some
  # rebuilds and because electon did not backport and release the fix for CVE-2026-125350 yet.
  #
  # [CVE-2026-125350]: https://chromium-review.googlesource.com/c/chromium/src/+/8762073
  # [patches]: https://chromium.googlesource.com/chromium/src/+/refs/tags/157.0.8103.50/third_party/libxslt/chromium/
  withSystemXslt = isElectron;

  # https://source.chromium.org/chromium/chromium/src/+/master:build/linux/unbundle/replace_gn_files.py
  gnSystemLibraries = [
    # TODO:
    # "ffmpeg"
    # "snappy"
    "flac"
    "libjpeg"
    # Use the vendored libwebp for M124+ until we figure out how to solve:
    # Running phase: configurePhase
    # ERROR Unresolved dependencies.
    # //third_party/libavif:libavif_enc(//build/toolchain/linux/unbundle:default)
    #   needs //third_party/libwebp:libwebp_sharpyuv(//build/toolchain/linux/unbundle:default)
    # "libwebp"
  ]
  ++ lib.optionals withSystemXslt [
    "libxml"
    "libxslt" # depends on libxml, always remove or re-add as a pair
  ]
  ++ [
    # "opus"
  ];

  # build paths and release info
  packageName = extraAttrs.packageName or extraAttrs.name;
  buildType = "Release";
  buildPath = "out/${buildType}";
  libExecPath = "$out/libexec/${packageName}";

  ungoogler = ungoogled-chromium {
    inherit (upstream-info.deps.ungoogled-patches) rev hash;
  };

  # There currently isn't a (much) more concise way to get a stdenv
  # that uses lld as its linker without bootstrapping pkgsLLVM; see
  # https://github.com/NixOS/nixpkgs/issues/142901
  buildPlatformLlvmStdenv =
    let
      llvmPackages = pkgsBuildBuild.rustc.llvmPackages;
    in
    overrideCC llvmPackages.stdenv (
      llvmPackages.stdenv.cc.override {
        inherit (llvmPackages) bintools;
      }
    );

  rustTools = symlinkJoin {
    name = "rustTools";
    paths = [
      buildPackages.rust-bindgen
      buildPackages.rustfmt
    ];
  };

  _crubit =
    {
      "156" = {
        version = "0-unstable-2026-09-09";
        rev = "a355b02da81bc9f350925c73ec0322ce4d5140f1";
        hash = "sha256-Z2wsYe2Tln+CeAV9naC1QRnmvrz3HZXF06cNIp1RqU4=";
        cargoHash = "sha256-5EB6yTk+eGffjUK/TXf6ZxCU0p05Dh1nL8q3Nl6TiiY=";
      };
      "157" = {
        version = "0-unstable-2026-09-30";
        rev = "20dc640430bd60ff2f7f8dbf69c311c5f807adde";
        hash = "sha256-rfqmDsqdABuUIDHOu+pLjExbWMbhdvB5U82oxvCTBHA=";
        cargoHash = "sha256-oTuGEb0NK+pC9X6kwt6C6qFW6sIWp6j+m5ySv3VXgVA=";
      };
      "158" = {
        version = "0-unstable-2026-10-15";
        rev = "d757594f6f7ac27c0cf9c8ea63d9136f8e1f77ae";
        hash = "sha256-0I3zO0Kit6Cu2AuEXJ7Gr1wa5tVlvS+b8kw3NUBfvns=";
        cargoHash = "sha256-yp57PHbCMy4YDXfsqdt9ZPSL5ZDYylM2DQxQYJng7fA=";
      };
      "159" = {
        version = "0-unstable-2026-11-04";
        rev = "6cdbd6b427cbaf539e32c84d8df42a4830981304";
        hash = "sha256-JTs4owGd6Jo8EjRQKubPsf7N4mGypzx1ZLw61BoZI+0=";
        cargoHash = "sha256-TB9WL5dylPrXH8yRHGLi/CuS8fPTA04qyRIhR2il0A0=";
      };
    }
    .${lib.versions.major upstream-info.version};

  crubit = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "crubit";

    inherit (_crubit) version cargoHash;

    __structuredAttrs = true;

    src = fetchFromGitiles {
      url = "https://chromium.googlesource.com/external/github.com/google/crubit.git";
      # https://chromium.googlesource.com/chromium/src/+/154.0.8037.57/tools/rust/update_rust.py#48
      inherit (_crubit) rev hash;
    };

    patches =
      lib.optionals (!chromiumVersionAtLeast "157") [
        (fetchpatch {
          # https://github.com/google/crubit/pull/2095
          url = "https://github.com/google/crubit/commit/c5262df866c8e16c7e53adf0e4e50203e6e11648.patch";
          includes = [ "cc_bindings_from_rs/generate_bindings/format_type.rs" ];
          hash = "sha256-HLfSp7DaLkhodjZDkzAnKtBPJz5D0x9JdbQQgrCD1tY=";
        })
        (fetchpatch {
          # needed for patch below
          name = "partial-rustfmt.patch";
          # https://github.com/google/crubit/pull/2151
          url = "https://github.com/google/crubit/commit/3ed0fa613223e09172e22363953f6587fe5d8bb7.patch";
          includes = [ "cc_bindings_from_rs/rustversion_impl.rs" ];
          hash = "sha256-+JMYo6ujPF4lQNUUAXwV6D2A4Ss39y8fh+V9lv8BZ2I=";
        })
      ]
      ++ lib.optionals (!chromiumVersionAtLeast "158") [
        (fetchpatch {
          name = "fix-rust-1.99-compat.patch";
          # https://github.com/google/crubit/pull/2204
          url = "https://github.com/google/crubit/commit/943b515b25ca3868050b3ea3410b0b979ccc28a2.patch";
          hash = "sha256-pgoAX+pjliRM230w2GS07hbrR2USe5heQP4ETjiacrA=";
        })
      ];

    buildInputs = [
      buildPackages.rustc.llvmPackages.llvm
    ];

    cargoBuildFlags = [
      # https://chromium.googlesource.com/chromium/src/+/154.0.8037.57/tools/rust/build_crubit.py#130
      "--bin"
      "cc_bindings_from_rs"
    ];

    cargoTestFlags = finalAttrs.cargoBuildFlags;

    # https://doc.rust-lang.org/error_codes/E0554.html
    env.RUSTC_BOOTSTRAP = 1;
  });

  gnrt = rustPlatform.buildRustPackage (finalAttrs: {
    pname = "gnrt";
    version = "0-unstable";

    __structuredAttrs = true;

    # TODO: Rework how chromium and electron pass src to gnrt or offload gnrt entirely
    src = upstream-info.gclientDeps."src".path or chromiumDeps."src";
    sourceRoot =
      lib.optionalString (!finalAttrs.src.unpack or false) "${finalAttrs.src.name}/"
      + "tools/crates/gnrt";

    # -vendor-staging does not inherit zstd from top-level, so we need
    # to use rustPlatform.fetchCargoVendor despite rustPlatform.buildRustPackage
    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (finalAttrs)
        pname
        version
        src
        sourceRoot
        ;
      nativeBuildInputs = [ zstd ];
      hash = "sha256-hb/HSco4PeudjnZFGb2+IHw4rQ7ShI42XWqKOwdgrb4=";
    };

    nativeBuildInputs = [
      zstd
      pkg-config
    ];

    buildInputs = [
      openssl
    ];

    meta.mainProgram = "gnrt";
  });

  # esbuild binary needs to match the version in the vendored node_modules:
  # https://chromium.googlesource.com/devtools/devtools-frontend/+/66df492aaa0129d090937e933dd44c5389ab24d2/package.json#57
  esbuild = buildGoModule (finalAttrs: {
    pname = "esbuild";
    version = "0.28.2";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "evanw";
      repo = "esbuild";
      tag = "v${finalAttrs.version}";
      hash = "sha256-I1u+9U5Oj/KzxSjCxwyitwSuDKimatkbC3R2OtaUsfM=";
    };

    vendorHash = "sha256-+BfxCyg0KkDQpHt/wycy/8CTG6YBA/VJvJFhhzUnSiQ=";
  });

  chromiumRosettaStone = {
    cpu =
      platform:
      let
        name = platform.parsed.cpu.name;
      in
      (
        {
          "x86_64" = "x64";
          "i686" = "x86";
          "arm" = "arm";
          "aarch64" = "arm64";
          "riscv64" = "riscv64";
        }
        .${platform.parsed.cpu.name} or (throw "no chromium Rosetta Stone entry for cpu: ${name}")
      );
    os =
      platform:
      if platform.isLinux then
        "linux"
      else
        throw "no chromium Rosetta Stone entry for os: ${platform.config}";
  };

  isElectron = packageName == "electron";
  rustcVersion = buildPackages.rustc.version;
  llvmVersion = buildPackages.rustc.llvmPackages.llvm.version;

  chromiumDeps = lib.mapAttrs (
    path: args:
    fetchFromGitiles (
      removeAttrs args [ "recompress" ]
      // lib.optionalAttrs args.recompress or false {
        name = "source.tar.zstd";
        downloadToTemp = false;
        passthru.unpack = true;
        nativeBuildInputs = [ zstd ];
        postFetch = ''
          tar \
            --use-compress-program="zstd -T$NIX_BUILD_CORES" \
            --sort=name \
            --mtime="1970-01-01" \
            --owner=root --group=root \
            --numeric-owner --mode=go=rX,u+rw,a-s \
            --remove-files \
            --directory="$out" \
            -cf "$TMPDIR/source.zstd" .
          mv "$TMPDIR/source.zstd" "$out"
        '';
      }
    )
  ) upstream-info.DEPS;

  unpackPhaseSnippet = lib.concatStrings (
    lib.mapAttrsToList (
      path: dep:
      (
        if dep.unpack or false then
          ''
            mkdir -p ${path}
            pushd ${path}
            unpackFile ${dep}
            popd
          ''
        else
          ''
            mkdir -p ${dirOf path}
            cp -r ${dep}/. ${path}
          ''
      )
      + ''
        chmod u+w -R ${path}
      ''
    ) chromiumDeps
  );

  npmDeps_chromium-bidi =
    (fetchNpmDeps {
      src = chromiumDeps."src";
      sourceRoot = "${chromiumDeps."src".name}/third_party/chromium-bidi";
      hash = "sha256-VSIoits97mKHHhLRxh7zVLn8p3ZN9LGL8jRQsKmCyEE=";
    }).overrideAttrs
      (_: {
        # TODO: npmRegistryOverridesString does not appear to work for airlock-proxy.uplink.goog:999
        postPatch = ''
          substituteInPlace package-lock.json \
            --replace-fail "http://airlock-proxy.uplink.goog:999/npm/artifact-foundry-prod/ah-3p-staging-npm/" "https://registry.npmjs.org/"
        '';
      });

  # FIXME: We can't use fetchNpmDeps for third_party/devtools-frontend because of:
  # "warning: 755 out of 759 packages (99.5%) are missing 'resolved' URLs and will not be cached."
  npmDeps_devtools-frontend = fetchzip {
    # https://chromium.googlesource.com/devtools/devtools-frontend/+/047c90eca37c7170d826d72245d5df9281989cf3/DEPS#273
    url = "https://commondatastorage.googleapis.com/chromium-nodejs/devtools-frontend/c67f72622077f8d20a0d641e63f95772120577b846ace3e3d434db9f13188350";
    extension = "tar.gz";
    stripRoot = false;
    hash = "sha256-mNnTa+1IcJzCDV7rrpgQ2XabvcO6b/ltr8o09UXeZhY=";
  };

  base = rec {
    pname = "${lib.optionalString ungoogled "ungoogled-"}${packageName}-unwrapped";
    inherit (upstream-info) version;
    inherit packageName buildType buildPath;

    unpackPhase = ''
      runHook preUnpack

      ${unpackPhaseSnippet}
      sourceRoot=src

      runHook postUnpack
    '';

    npmRoot = "third_party/node";
    npmDeps =
      (fetchNpmDeps {
        src = chromiumDeps."src";
        sourceRoot =
          lib.optionalString (!chromiumDeps."src".unpack or false) "${chromiumDeps."src".name}/" + npmRoot;
        hash = upstream-info.deps.npmHash;
      }).overrideAttrs
        (p: {
          # TODO: npmRegistryOverridesString does not appear to work for airlock-proxy.uplink.goog:999
          postPatch = lib.optionalString (chromiumVersionAtLeast "157") ''
            substituteInPlace package-lock.json \
              --replace-fail "http://airlock-proxy.uplink.goog:999/npm/artifact-foundry-prod/ah-3p-staging-npm/" "https://registry.npmjs.org/"
          '';
          nativeBuildInputs = p.nativeBuildInputs or [ ] ++ [ zstd ];
        });

    nativeBuildInputs = [
      ninja
      gnChromium
      bashInteractive # needed for compgen in buildPhase -> process_template
      pkg-config
      python3WithPackages
      perl
      which
      buildPackages.rustc.llvmPackages.bintools
      bison
      gperf
    ]
    ++ lib.optionals (!isElectron) [
      nodejs
      npmHooks.npmConfigHook
    ]
    ++ lib.optionals (chromiumVersionAtLeast "151") [
      go # third_party/dawn/tools/generate-sources-gn.py
    ]
    ++ lib.optionals (chromiumVersionAtLeast "154") [
      cargo
    ];

    depsBuildBuild = [
      buildPlatformLlvmStdenv
      buildPlatformLlvmStdenv.cc
      pkg-config
      libuuid
    ]
    # When cross-compiling, chromium builds a huge proportion of its
    # components for both the `buildPlatform` (which it calls
    # `host`) as well as for the `hostPlatform` -- easily more than
    # half of the dependencies are needed here.  To avoid having to
    # maintain a separate list of buildPlatform-dependencies, we
    # simply throw in the kitchen sink.
    # ** Because of overrides, we have to copy the list as it otherwise mess with splicing **
    ++ [
      (buildPackages.libopus.override { withCustomModes = true; })
      bzip2
      flac
      speex
      libevent
      expat
      libjpeg
      snappy
      libcap
      minizip
      libwebp
      libusb1
      re2
      ffmpeg
    ]
    ++ lib.optionals withSystemXslt [
      libxslt
      libxml2
    ]
    ++ [
      nasm
      nspr
      nss
      util-linux
      alsa-lib
      libkrb5
      glib
      gtk3
      dbus-glib
      libxscrnsaver
      libxcursor
      libxtst
      libxshmfence
      libGLU
      libGL
      libgbm
      pciutils
      protobuf
      speechd-minimal
      libxdamage
      at-spi2-core
      pipewire
      libva
      libdrm
      wayland
      libxkbcommon
      curl
      libepoxy
      libffi
      libevdev
    ]
    ++ lib.optional systemdSupport systemdLibs
    ++ lib.optionals cupsSupport [
      libgcrypt
      cups
    ]
    ++ [
      libpulseaudio
    ];

    buildInputs = [
      (libopus.override { withCustomModes = true; })
      bzip2
      flac
      speex
      libevent
      expat
      libjpeg
      snappy
      libcap
      minizip
      libwebp
      libusb1
      re2
      ffmpeg
    ]
    ++ lib.optionals withSystemXslt [
      libxslt
      libxml2
    ]
    ++ [
      nasm
      nspr
      nss
      util-linux
      alsa-lib
      libkrb5
      glib
      gtk3
      dbus-glib
      libxscrnsaver
      libxcursor
      libxtst
      libxshmfence
      libGLU
      libGL
      dri-pkgconfig-stub
      libgbm
      pciutils
      protobuf
      speechd-minimal
      libxdamage
      at-spi2-core
      pipewire
      libva
      libdrm
      wayland
      libxkbcommon
      curl
      libepoxy
      libffi
      libevdev
    ]
    ++ lib.optional systemdSupport systemdLibs
    ++ lib.optionals cupsSupport [
      libgcrypt
      cups
    ]
    ++ [
      libpulseaudio
    ];

    patches = [
      ./patches/cross-compile.patch
    ]
    ++ lib.optionals (!chromiumVersionAtLeast "153") [
      # Optional patch to use SOURCE_DATE_EPOCH in compute_build_timestamp.py (should be upstreamed):
      # Stopped applying with M153 due to formatting.
      ./patches/no-build-timestamps.patch
    ]
    ++ lib.optionals (packageName == "chromium") [
      # This patch is limited to chromium and ungoogled-chromium because electron-source sets
      # enable_widevine to false.
      #
      # The patch disables the automatic Widevine download (component) that happens at runtime
      # completely (~/.config/chromium/WidevineCdm/). This would happen if chromium encounters DRM
      # protected content or when manually opening chrome://components.
      #
      # It also prevents previously downloaded Widevine blobs in that location from being loaded and
      # used at all, while still allowing the use of our -wv wrapper. This is because those old
      # versions are out of out our control and may be vulnerable, given we literally disable their
      # auto updater.
      #
      # bundle_widevine_cdm is available as gn flag, but we cannot use it, as it expects a bunch of
      # files Widevine files at configure/compile phase that we don't have. Changing the value of the
      # BUNDLE_WIDEVINE_CDM build flag does work in the way we want though.
      # We also need enable_widevine_cdm_component to be false. Unfortunately it isn't exposed as gn
      # flag (declare_args) so we simply hardcode it to false.
      ./patches/${lib.optionalString (chromiumVersionAtLeast "150") "chromium-150-"}widevine-disable-auto-download-allow-bundle.patch
    ]
    ++ lib.optionals (!chromiumVersionAtLeast "150") [
      # Required to fix the build with a more recent wayland-protocols version
      # (we currently package 1.26 in Nixpkgs while Chromium bundles 1.21):
      # Source: https://bugs.chromium.org/p/angleproject/issues/detail?id=7582#c1
      ./patches/angle-wayland-include-protocol.patch
    ]
    ++ [
      # Chromium reads initial_preferences from its own executable directory
      # This patch modifies it to read /etc/chromium/initial_preferences
      ./patches/chromium-initial-prefs.patch
    ]
    ++ lib.optionals (versionRange "141" "150") [
      # Rebased partial revert of https://chromium-review.googlesource.com/c/chromium/src/+/4596177
      # due to https://chromium-review.googlesource.com/c/chromium/src/+/6897026
      # allowing us to use our rustc and our clang.
      ./patches/chromium-141-rust.patch
    ]
    ++ lib.optionals (chromiumVersionAtLeast "150") [
      # Rebased variant of the patch above due to
      # https://chromium-review.googlesource.com/c/chromium/src/+/7858711
      ./patches/chromium-150-rust.patch
    ]
    ++ [
      # Modify the nodejs version check added in https://chromium-review.googlesource.com/c/chromium/src/+/6334038
      # to look for the minimal version, not the exact version (major.minor.patch). The linked CL makes a case for
      # preventing compilations of chromium with versions below their intended version, not about running the very
      # exact version or even running a newer version.
      ./patches/chromium-136-nodejs-assert-minimal-version-instead-of-exact-match.patch
    ]
    ++ [
      (fetchpatch {
        # Unbreak building with Rust 1.89+ which introduced
        # a new mismatched_lifetime_syntaxes lint.
        # https://issues.chromium.org/issues/424424323
        name = "chromium-138-rust-1.86-mismatched_lifetime_syntaxes.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/6658267
        url = "https://chromium.googlesource.com/chromium/src/+/94a87ff38c51fd1a71980a5051d3553978391608^!?format=TEXT";
        decode = "base64 -d";
        includes = [ "build/rust/cargo_crate.gni" ];
        hash = "sha256-xf1Jq5v3InXkiVH0uT7+h1HPwZse5MDcHKuJNjSLR6k=";
      })
    ]
    ++ lib.optionals (!chromiumVersionAtLeast "154" && !ungoogled) [
      # Same as the patch above, but from ungoogled-chromium and much
      # cleaner (and smaller) than reverting an endless chain of CLs.
      (fetchpatch {
        name = "ungoogled-chromium-145-build-with-wasm-rollup.patch";
        # https://github.com/ungoogled-software/ungoogled-chromium/blob/145.0.7632.159-1/patches/core/ungoogled-chromium/build-with-wasm-rollup.patch
        url = "https://github.com/ungoogled-software/ungoogled-chromium/raw/refs/tags/145.0.7632.159-1/patches/core/ungoogled-chromium/build-with-wasm-rollup.patch";
        hash = "sha256-Ho5I33FOgtYHvKSZlWXWuBaqnSHqy4+f6EZdiL+/rRQ=";
      })
    ]
    ++ lib.optionals (versionRange "154" "155" && !ungoogled) [
      # Error: Cannot find module @rollup/rollup-linux-x64-gnu.
      # Essentially build-with-wasm-rollup.patch from the not yet merged PR for M154:
      # https://github.com/ungoogled-software/ungoogled-chromium/pull/3966
      (fetchpatch {
        name = "ungoogled-chromium-154-build-with-wasm-rollup.patch";
        # https://github.com/ungoogled-software/ungoogled-chromium/blob/150.0.7871.46-1/patches/core/ungoogled-chromium/build-with-wasm-rollup.patch
        url = "https://github.com/ungoogled-software/ungoogled-chromium/raw/refs/tags/150.0.7871.46-1/patches/core/ungoogled-chromium/build-with-wasm-rollup.patch";
        excludes = [ "third_party/devtools-frontend/src/scripts/build/ninja/bundle.gni" ];
        hash = "sha256-o+jpDMfelVSTGcT9Ehl6zg92GOXg0cOP25MHYzOH4RQ=";
      })
    ]
    ++ lib.optionals (!ungoogled) [
      # Revert CL 7457194 to fix the following error:
      #  ERROR at //chrome/test/BUILD.gn:6355:9: Unable to load "/build/src/components/variations/test_data/cipd/BUILD.gn".
      #  "//components/variations/test_data/cipd:single_group_per_study_prefer_existing_behavior_seed",
      (fetchpatch {
        name = "chromium-146-revert-Add-finch-seeds-to-desktop-perf-builds.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7457194
        url = "https://chromium.googlesource.com/chromium/src/+/d2e8a550eece6051372da94a475a8661da203106^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-tJ//HE7o9R8nSQDGhi+MKXdNUwnkCZI++CzpAmFn2YY=";
      })
    ]
    ++ lib.optionals (versionRange "146" "148" && lib.versionOlder llvmVersion "23") [
      # clang++: error: unknown argument: '-fsanitize-ignore-for-ubsan-feature=array-bounds'
      (fetchpatch {
        name = "chromium-146-revert-Update-fsanitizer=array-bounds-config.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7539408
        url = "https://chromium.googlesource.com/chromium/src/+/acb47d9a6b56c4889a2ed4216e9968cfc740086c^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-WZsN2qm6lX121bDf7SoN75flXtCTmPPpwtHK0ayjkPc=";
      })
    ]
    ++ lib.optionals (!versionRange "146" "147") [
      # Fix building with stable Rust 1.95 (https://issues.chromium.org/issues/480176523):
      #  error[E0425]: cannot find type `LaneCount` in module `core::simd`
      #  --> ../../third_party/rust/chromium_crates_io/vendor/bytemuck-v1/src/zeroable.rs:234:15
      ./patches/chromium-142-bytemuck-rust-1.95.patch
    ]
    ++ lib.optionals (chromiumVersionAtLeast "147" && lib.versionOlder llvmVersion "23") [
      # clang++: error: unknown argument: '-fno-lifetime-dse'
      ./patches/chromium-147-llvm-22.patch
    ]
    ++ lib.optionals (versionRange "148" "149" && lib.versionOlder llvmVersion "23") [
      # clang++: error: unknown argument: '-fsanitize-ignore-for-ubsan-feature=return'
      (fetchpatch {
        name = "chromium-148-revert-build-Add--fsanitizer=return-config.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7629257
        url = "https://chromium.googlesource.com/chromium/src/+/99ba1f5302f9433efdb4df302cb7b7de56c72e4c^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-/qzzxwTdPMwIdsqD/G02S7kKHCj3QxECL+g1WYEaWmU=";
      })
      # ERROR Unresolved dependencies.
      # //apps:apps(//build/toolchain/linux/unbundle:default)
      #   needs //build/config/compiler:sanitize_return(//build/toolchain/linux/unbundle:default)
      (fetchpatch {
        name = "chromium-148-revert-build-Enable--fsanitizer=return-config.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7629258
        url = "https://chromium.googlesource.com/chromium/src/+/9357bfbea03753fe52264c9ec36abe74f48cfef5^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-14fTHNh3vGsf4KgeH8uLX+aK3lrjK0VKd1dfK1g7r0I=";
      })
      # [33377/55552] LINK ./mksnapshot
      # ld.lld: error: undefined symbol: __sanitizer_set_death_callback
      # https://gitlab.archlinux.org/archlinux/packaging/packages/chromium/-/blob/148.0.7778.96-1/PKGBUILD#L168-174
      (fetchpatch {
        name = "archlinux-chromium-146-drop-unknown-clang-flag.patch";
        url = "https://gitlab.archlinux.org/archlinux/packaging/packages/chromium/-/raw/148.0.7778.96-1/chromium-146-drop-unknown-clang-flag.patch";
        hash = "sha256-jR0G9z2R8VGl2tkB3u0368RyWM1J6qYXqNWwKkYd5zU=";
      })
    ]
    ++ lib.optionals (versionRange "151" "153" && lib.versionOlder llvmVersion "23") [
      # Revert CL 7911761 to help the patch below to apply cleanly.
      (fetchpatch {
        name = "chromium-151-revert-Fix-is_wasm-compile-for-supersize.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7911761
        url = "https://chromium.googlesource.com/chromium/src/+/160ccfd3b5a2dbab95516928716ae586e17de84b^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-musbcTi2XMnJXW79gG+kr9qcYJZ25fv6MeIeId/nAwI=";
      })
    ]
    ++ lib.optionals (versionRange "149" "153" && lib.versionOlder llvmVersion "23") [
      # clang++: error: unknown argument: '-fdiagnostics-show-inlining-chain'
      # clang++: error: unknown argument: '-fsanitize-ignore-for-ubsan-feature=array-bounds'
      # clang++: error: unknown argument: '-fsanitize-ignore-for-ubsan-feature=return'
      ./patches/chromium-149-llvm-22.patch
    ]
    ++ lib.optionals (versionRange "153" "155" && lib.versionOlder llvmVersion "23") [
      # Rebased variant of the patch above
      ./patches/chromium-153-llvm-22.patch
    ]
    ++ lib.optionals (chromiumVersionAtLeast "155" && lib.versionOlder llvmVersion "23") [
      # Extended variant of the patch above because of
      # clang++: error: unknown argument: '-fsanitize-ignore-for-ubsan-feature=unreachable'
      ./patches/chromium-155-llvm-22.patch
    ]
    ++ lib.optionals (versionRange "149" "158" && stdenv.hostPlatform.isAarch64) [
      # [43731/56364] CXX obj/media/gpu/sandbox/sandbox/hardware_video_decoding_sandbox_hook_linux.o
      # FAILED: [code=1] obj/media/gpu/sandbox/sandbox/hardware_video_decoding_sandbox_hook_linux.o
      # clang++ -MD -MF obj/media/gpu/sandbox/sandbox/hardware_video_decoding_sandbox_hook_linux.o.d [...]
      # ../../media/gpu/sandbox/hardware_video_decoding_sandbox_hook_linux.cc:123:9: error: use of undeclared identifier 'ERROR'
      #   123 |     LOG(ERROR) << "dlopen(radeonsi_dri.so) failed with error: " << dlerror();
      #       |         ^~~~~
      ./patches/chromium-149-use-of-undeclared-identifier-ERROR.patch
    ]
    ++ lib.optionals (versionRange "148" "149") [
      # ninja: error: '../../third_party/rust-toolchain/bin/rustc', needed by 'phony/default_for_rust_host_build_tools_rust_bin_inputs', missing and no known rule to make it
      (fetchpatch {
        name = "chromium-148-revert-Reland-build-use-tool-inputs-instead-of-siso-config-for-rust-actions.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7719879
        url = "https://chromium.googlesource.com/chromium/src/+/9193ab90af24c23ee983e0a8da9bed45712f0d26^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-7xg8IZ2gO+Wtnv7lWLVE3lLpcmMgvtDtcWwUuMBzkrE=";
      })
    ]
    ++ lib.optionals (versionRange "150" "151") [
      # ninja: Entering directory `out/Release'
      # ninja: error: 'ar', needed by 'default_for_rust_host_build_tools/obj/build/rust/allocator/liballoc_error_handler_impl.a', missing and no known rule to make it
      (fetchpatch {
        name = "chromium-150-backport-build--Omit-ar-from-inputs-when-resolved-via--PATH.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/7904982
        url = "https://chromium.googlesource.com/chromium/src/+/60f987d8d5f7272793a40290d060b8f50933f825^!?format=TEXT";
        decode = "base64 -d";
        hash = "sha256-MryWxSwBxSIONhl3X1cDxTWwNWy8a4yt/sqkrueSUNs=";
      })
    ]
    ++ lib.optionals (versionRange "151" "152") [
      # ERROR Unresolved dependencies.
      # //tools/metrics:metrics_metadata(//build/toolchain/linux/unbundle:default)
      #   needs //tools/metrics:histograms_xml(//build/toolchain/linux/unbundle:default)
      (fetchpatch {
        name = "chromium-151-backport-don't-depends-on-histograms.xml-if-it-is-not-git-checkout.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/8019063
        url = "https://chromium.googlesource.com/chromium/src/+/27f8690db999f6e56f0af7a9ea3d28a019ed72ca^!?format=TEXT";
        decode = "base64 -d";
        hash = "sha256-nKu1NEuBWYCmHC2P33BqULVU6uK//kBIEOx+fXIwsuQ=";
      })
    ]
    ++ lib.optionals (chromiumVersionAtLeast "151") [
      # third_party/dawn/tools/generate-sources-gn.py expects a Go binary in
      # third_party/dawn/tools/golang/linux-amd64/bin/go for x86_64 and
      # third_party/dawn/tools/golang/linux-arm64/bin/go for aarch64,
      # which is annoying, so let's make it use Go from $PATH for
      # both (all) architectures instead.
      ./patches/chromium-151-dawn-use-Go-from-PATH.patch
    ]
    ++ lib.optionals (versionRange "151.0.7922.169" "157" && !ungoogled) [
      # Don't show misleading Terms of Service dialog on first run that literally says [^1]
      #
      # > This Space Intentionally Blank
      # >
      # > In official builds this space will show the terms of service.
      #
      # "official builds" refers to offical Google Chrome builds, not Chromium, for which we
      # explicitly set is_official_build=true as gn flag. If this does ever change to something
      # actually worthwhile, we can drop this revert and update our VM test to handle this dialog.
      # Exclude ungoogled-chromium, as it ships its own variant of this patch.
      # [^1]: https://chromium.googlesource.com/chromium/src/+/151.0.7922.169/components/resources/terms/terms_chromium.txt
      #
      # Fixed in M157+ thanks to https://chromium-review.googlesource.com/c/chromium/src/+/8500082
      (fetchpatch {
        name = "chromium-151-revert-Show-Linux-first-run-terms-of-service-dialog-by-default.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/8257374
        url = "https://chromium.googlesource.com/chromium/src/+/ae9b17ac975d4b10af762e9344083d858f1347ce^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        includes = [ "chrome/browser/first_run/first_run.h" ];
        hash = "sha256-d1Zm2flZPG++ROF4CCawn9U8T7/qgZFMHTXArqIShTk=";
      })
    ]
    ++ lib.optionals (versionRange "152" "155") [
      # ERROR at //build/rust/crubit/BUILD.gn:31:19: Unable to load "/build/src/third_party/rust-toolchain/lib/third_party/crubit/BUILD.gn".
      #   public_deps = [ "$crubit_src_dir:cpp_api_from_rust_bindings_cpp_deps" ]
      #                   ^----------------------------------------------------
      #
      # Source: https://github.com/ungoogled-software/ungoogled-chromium/pull/3928
      # by https://github.com/Ahrotahn (ungoogled-chromium, BSD-3-Clause)
      ./patches/ungoogled-chromium-152-crubit.patch
    ]
    ++ lib.optionals (versionRange "152" "153" && lib.versionOlder llvmVersion "23") [
      # error: unknown argument: '-fno-lifetime-safety-inference'
      # error: unknown argument: '-fno-experimental-lifetime-safety-tu-analysis'
      ./patches/chromium-152-dawn-llvm-22.patch
    ]
    ++ lib.optionals (chromiumVersionAtLeast "153") [
      (fetchpatch {
        name = "chromium-153-revert-DEPS-use-DEPS-provided-python-instead-of-a-system-one.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/8160801
        url = "https://chromium.googlesource.com/chromium/src/+/ce8851b40f37e74adcb7813256930792f35b8039^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        includes = [ ".gn" ];
        hash = "sha256-xrtu5YhxJtBFlKpQCqRR1BBkJyiN/DW+aUCVB1zZVHI=";
      })
    ]
    ++ lib.optionals (versionRange "153" "154") [
      (fetchpatch {
        name = "chromium-153-revert-Migrate-OpenType-format-check-bindings-to-Crubit.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/8244248
        url = "https://chromium.googlesource.com/chromium/src/+/493e6c3911e33cc356856bafbffc6cf95521266b^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        hash = "sha256-+5lddQSOJz7XTZanDl3/lqQ7CQhnCVzvUMpxvE3Sz2c=";
      })
    ]
    ++ lib.optionals (versionRange "153" "155") [
      (fetchpatch {
        name = "chromium-153-revert-devtools-frontend-Remove-TSGO-flag.patch";
        # https://chromium-review.googlesource.com/c/devtools/devtools-frontend/+/8193297
        url = "https://chromium.googlesource.com/devtools/devtools-frontend/+/2691b4ae139d2e7b6244f05139a0b85082c7473c^!?format=TEXT";
        decode = "base64 -d";
        stripLen = 1;
        extraPrefix = "third_party/devtools-frontend/src/";
        revert = true;
        hash = "sha256-Dip5axpXSJbdGmtS7t81nLCvjRPBSkAuJA4Lo6MFKLw=";
      })
    ]
    ++ lib.optionals (versionRange "159" "160") [
      # ERROR Unresolved dependencies.
      # //chrome/browser/vr:xr_browser_tests_vr_required(//build/toolchain/linux/unbundle:default)
      #   needs //device/vr:openxr_data(//build/toolchain/linux/unbundle:default)
      (fetchpatch {
        name = "chromium-159-backport-vr-Guard-device-vr-openxr_data-dep-with-enable_openxr.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/8846136
        url = "https://chromium.googlesource.com/chromium/src/+/0f6843da2e00af0250bfebe50e83718108c9046b^!?format=TEXT";
        decode = "base64 -d";
        hash = "sha256-U+2qDI9CQqMPmxLmCwWfNWpN3zDksVNWUPu5MVRI0hg=";
      })
    ]
    ++ lib.optionals (chromiumVersionAtLeast "159" && lib.versionOlder llvmVersion "24") [
      # error: invalid value 'typefunchashpointersplit' in '-falloc-token-mode=typefunchashpointersplit'
      (fetchpatch {
        name = "chromium-159-revert-PA-Introduce-Clang-AllocToken-s-TypeFuncHash-mode.patch";
        # https://chromium-review.googlesource.com/c/chromium/src/+/8603136
        url = "https://chromium.googlesource.com/chromium/src/+/ae0b25bdd57f2ede7e51fe9d6eef2c4ab39f466e^!?format=TEXT";
        decode = "base64 -d";
        revert = true;
        includes = [ "build/config/sanitizers/BUILD.gn" ];
        hash = "sha256-CY1V4GpwKxjyQHqa0bEzlnDBrBhTgciSj08vN4uVMxc=";
      })
    ];

    postPatch =
      # TODO: reuse mkGnFlags for this
      # TODO: reflow
      lib.optionalString (!isElectron) ''
        cp ${./files/gclient_args.gni} build/config/gclient_args.gni
        chmod u+w build/config/gclient_args.gni
        echo 'checkout_mutter = false' >> build/config/gclient_args.gni
        echo 'checkout_glic_e2e_tests = false' >> build/config/gclient_args.gni
        echo 'checkout_clusterfuzz_data = false' >> build/config/gclient_args.gni
      ''
      + lib.optionalString (!isElectron) ''

        echo 'LASTCHANGE=${upstream-info.DEPS."src".rev}-refs/tags/${version}@{#0}' > build/util/LASTCHANGE
        echo "$SOURCE_DATE_EPOCH" > build/util/LASTCHANGE.committime

        cat << EOF > gpu/config/gpu_lists_version.h
        /* Generated by lastchange.py, do not edit.*/
        #ifndef GPU_CONFIG_GPU_LISTS_VERSION_H_
        #define GPU_CONFIG_GPU_LISTS_VERSION_H_
        #define GPU_LISTS_VERSION "${upstream-info.DEPS."src".rev}"
        #endif  // GPU_CONFIG_GPU_LISTS_VERSION_H_
        EOF

        cat << EOF > skia/ext/skia_commit_hash.h
        /* Generated by lastchange.py, do not edit.*/
        #ifndef SKIA_EXT_SKIA_COMMIT_HASH_H_
        #define SKIA_EXT_SKIA_COMMIT_HASH_H_
        #define SKIA_COMMIT_HASH "${upstream-info.DEPS."src/third_party/skia".rev}"
        #endif  // SKIA_EXT_SKIA_COMMIT_HASH_H_
        EOF

        echo -n '${upstream-info.DEPS."src/third_party/dawn".rev}' > gpu/webgpu/DAWN_VERSION

        mkdir -p third_party/jdk/current/bin
      ''
      + lib.optionalString (!isElectron) ''
        cat << EOF > gpu/webgpu/dawn_commit_hash.h
        /* Generated by lastchange.py, do not edit.*/
        #ifndef GPU_WEBGPU_DAWN_COMMIT_HASH_H_
        #define GPU_WEBGPU_DAWN_COMMIT_HASH_H_
        #define DAWN_COMMIT_HASH "${upstream-info.DEPS."src/third_party/dawn".rev}"
        #endif  // GPU_WEBGPU_DAWN_COMMIT_HASH_H_
        EOF
      ''
      + ''
        # Workaround/fix for https://bugs.chromium.org/p/chromium/issues/detail?id=1313361:
        substituteInPlace BUILD.gn \
          --replace '"//infra/orchestrator:orchestrator_all",' ""
        # Disable build flags that require LLVM 15:
        substituteInPlace build/config/compiler/BUILD.gn \
          --replace '"-Xclang",' "" \
          --replace '"-no-opaque-pointers",' ""
        # remove unused third-party
        for lib in ${toString gnSystemLibraries}; do
          if [ -d "third_party/$lib" ]; then
            find "third_party/$lib" -type f \
              \! -path "third_party/$lib/chromium/*" \
              \! -path "third_party/$lib/google/*" \
              \! -path "third_party/harfbuzz-ng/utils/hb_scoped.h" \
              \! -regex '.*\.\(gn\|gni\|isolate\)' \
              -delete
          fi
        done

        if [[ -e native_client/SConstruct ]]; then
          # Required for patchShebangs (unsupported interpreter directive, basename: invalid option -- '*', etc.):
          substituteInPlace native_client/SConstruct --replace "#! -*- python -*-" ""
        fi
        if [ -e third_party/harfbuzz-ng/src/src/update-unicode-tables.make ]; then
          substituteInPlace third_party/harfbuzz-ng/src/src/update-unicode-tables.make \
            --replace "/usr/bin/env -S make -f" "/usr/bin/make -f"
        fi
        if [ -e third_party/webgpu-cts/src/tools/run_deno ]; then
          chmod -x third_party/webgpu-cts/src/tools/run_deno
        fi
        if [ -e third_party/dawn/third_party/webgpu-cts/tools/run_deno ]; then
          chmod -x third_party/dawn/third_party/webgpu-cts/tools/run_deno
        fi

        # We want to be able to specify where the sandbox is via CHROME_DEVEL_SANDBOX
        substituteInPlace sandbox/linux/suid/client/setuid_sandbox_host.cc \
          --replace \
            'return sandbox_binary;' \
            'return base::FilePath(GetDevelSandboxPath());'

        substituteInPlace services/audio/audio_sandbox_hook_linux.cc \
          --replace \
            '/usr/share/alsa/' \
            '${alsa-lib}/share/alsa/' \
          --replace \
            '/usr/lib/x86_64-linux-gnu/gconv/' \
            '${glibc}/lib/gconv/' \
          --replace \
            '/usr/share/locale/' \
            '${glibc}/share/locale/'

      ''
      + ''
        # Allow to put extensions into the system-path.
        sed -i -e 's,/usr,/run/current-system/sw,' chrome/common/chrome_paths.cc

        # Add final newlines to scripts that do not end with one.
        # This is a temporary workaround until https://github.com/NixOS/nixpkgs/pull/255463 (or similar) has been merged,
        # as patchShebangs hard-crashes when it encounters files that contain only a shebang and do not end with a final
        # newline.
        find . -type f -perm -0100 -exec sed -i -e '$a\' {} +

        patchShebangs .
      ''
      + lib.optionalString ungoogled ''
        # Prune binaries (ungoogled only) *before* linking our own binaries:
        ${ungoogler}/utils/prune_binaries.py . ${ungoogler}/pruning.list || echo "some errors"
      ''
      + ''
        # Link to our own Node.js and Java (required during the build):
        mkdir -p third_party/node/linux/node-linux-x64/bin${lib.optionalString ungoogled " third_party/jdk/current/bin/"}
        ln -sf "${pkgsBuildHost.nodejs}/bin/node" third_party/node/linux/node-linux-x64/bin/node
        ln -s "${pkgsBuildHost.jdk17_headless}/bin/java" third_party/jdk/current/bin/
      ''
      + lib.optionalString stdenv.hostPlatform.isRiscV64 ''
        substituteInPlace third_party/node/node.py --replace-fail 'cmd = [GetBinaryPath()] + cmd_parts' 'cmd = [GetBinaryPath(), "--no-liftoff", "--wasm-num-compilation-tasks=0"] + cmd_parts'
        substituteInPlace third_party/swiftshader/src/Reactor/BUILD.gn --replace-fail 'llvm_dir = "../../third_party/llvm-10.0"' 'llvm_dir = "../../third_party/llvm-16.0"'
      ''
      + ''

        # Allow building against system libraries in official builds
        sed -i 's/OFFICIAL_BUILD/GOOGLE_CHROME_BUILD/' tools/generate_shim_headers/generate_shim_headers.py

      ''
      # https://chromium-review.googlesource.com/c/chromium/src/+/7677517
      # ninja: error: '../../third_party/gperf/cipd/bin/gperf', needed by 'gen/third_party/blink/renderer/core/css/parser/at_rule_descriptors.cc', missing and no known rule to make it
      + lib.optionalString (chromiumVersionAtLeast "148") ''
        mkdir -p third_party/gperf/cipd/bin
        ln -s "${pkgsBuildHost.gperf}/bin/gperf" third_party/gperf/cipd/bin/gperf
      ''
      # https://chromium-review.googlesource.com/c/chromium/src/+/7719879
      # ninja: error: '../../third_party/rust-toolchain/bin/rustc', needed by 'phony/default_for_rust_host_build_tools_rust_bin_inputs', missing and no known rule to make it
      + lib.optionalString (chromiumVersionAtLeast "149") ''
        mkdir -p third_party/rust-toolchain/bin
        ln -s "${buildPackages.rustc}/bin/rustc" third_party/rust-toolchain/bin/rustc
      ''
      + lib.optionalString (chromiumVersionAtLeast "154") ''
        mkdir -p third_party/typescript/linux-amd64/src
        ${
          if chromiumVersionAtLeast "155" then "cp -rv" else "ln -sv"
        } ${buildPackages.typescript}/lib/typescript third_party/typescript/linux-amd64/src/lib
      ''
      + lib.optionalString (chromiumVersionAtLeast "155") ''
        chmod u+w -R third_party/typescript/linux-amd64/src/lib
        patch --strip=1 --directory=third_party/typescript/linux-amd64/src --input=../3pp/patches/typescript_native_preview.patch
      ''
      + lib.optionalString (chromiumVersionAtLeast "154") ''

        mkdir -p third_party/devtools-frontend/src/third_party/esbuild
        ln -sv ${esbuild}/bin/esbuild third_party/devtools-frontend/src/third_party/esbuild/esbuild

        mkdir -p buildtools/linux64-format
        ln -sv ${buildPackages.rustc.llvmPackages.clang-tools}/bin/clang-format buildtools/linux64-format/clang-format

        ln -sv ${buildPackages.cargo}/bin/cargo third_party/rust-toolchain/bin/cargo
        ln -sv ${buildPackages.rustfmt}/bin/rustfmt third_party/rust-toolchain/bin/rustfmt
        ln -sv ${crubit}/bin/* third_party/rust-toolchain/bin/

        mkdir -p third_party/rust-toolchain/lib/third_party
        ln -sv ${crubit.src} third_party/rust-toolchain/lib/third_party/crubit

        mkdir -p third_party/rust-toolchain/lib/rustlib/src/rust
        cp -r ${rustPlatform.rustcSrc}/. third_party/rust-toolchain/lib/rustlib/src/rust/
        chmod u+w -R third_party/rust-toolchain/lib/rustlib
        ln -sv ${rustPlatform.rustVendorSrc} third_party/rust-toolchain/lib/rustlib/src/rust/library/vendor

        ${lib.getExe buildPackages.rustc} -V > third_party/rust-toolchain/VERSION
      ''
      + lib.optionalString (chromiumVersionAtLeast "158") ''
        cp -r ${npmDeps_devtools-frontend} third_party/devtools-frontend/src/node_modules
        patchShebangs third_party/devtools-frontend/src/node_modules
      ''
      + lib.optionalString (!isElectron && chromiumVersionAtLeast "157") ''
        substituteInPlace third_party/node/package-lock.json \
          --replace-fail "http://airlock-proxy.uplink.goog:999/npm/artifact-foundry-prod/ah-3p-staging-npm/" "https://registry.npmjs.org/"
      ''
      + lib.optionalString (packageName == "chromedriver") ''
        substituteInPlace third_party/chromium-bidi/package-lock.json \
          --replace-fail "http://airlock-proxy.uplink.goog:999/npm/artifact-foundry-prod/ah-3p-staging-npm/" "https://registry.npmjs.org/"
      ''
      +
        lib.optionalString (stdenv.hostPlatform == stdenv.buildPlatform && stdenv.hostPlatform.isAarch64)
          ''
            substituteInPlace build/toolchain/linux/BUILD.gn \
              --replace 'toolprefix = "aarch64-linux-gnu-"' 'toolprefix = ""'
          ''
      + lib.optionalString ungoogled ''
        ${ungoogler}/utils/patches.py . ${ungoogler}/patches
        ${ungoogler}/utils/domain_substitution.py apply -r ${ungoogler}/domain_regex.list -f ${ungoogler}/domain_substitution.list -c ./ungoogled-domsubcache.tar.gz .
      '';

    # Sadly, Chromium is not even -fstrict-flex-array=1 clean
    # See https://github.com/NixOS/nixpkgs/issues/499982#issuecomment-4062355720
    hardeningDisable = [ "strictflexarrays1" ];

    llvmCcAndBintools = symlinkJoin {
      name = "llvmCcAndBintools";
      paths = [
        buildPackages.rustc.llvmPackages.llvm
        buildPackages.rustc.llvmPackages.stdenv.cc
      ];
    };

    gnFlags = mkGnFlags (
      {
        # Main build and toolchain settings:
        # Create an official and optimized release build (only official builds
        # should be distributed to users, as non-official builds are intended for
        # development and may not be configured appropriately for production,
        # e.g. unsafe developer builds have developer-friendly features that may
        # weaken or disable security measures like sandboxing or ASLR):
        is_official_build = true;
        disable_fieldtrial_testing_config = true;

        # note: chromium calls buildPlatform "host" and calls hostPlatform "target"
        host_cpu = chromiumRosettaStone.cpu stdenv.buildPlatform;
        host_os = chromiumRosettaStone.os stdenv.buildPlatform;
        target_cpu = chromiumRosettaStone.cpu stdenv.hostPlatform;
        v8_target_cpu = chromiumRosettaStone.cpu stdenv.hostPlatform;
        target_os = chromiumRosettaStone.os stdenv.hostPlatform;

        # Build Chromium using the system toolchain (for Linux distributions):
        #
        # What you would expect to be called "target_toolchain" is
        # actually called either "default_toolchain" or "custom_toolchain",
        # depending on which part of the codebase you are in; see:
        # https://github.com/chromium/chromium/blob/d36462cc9279464395aea5e65d0893d76444a296/build/config/BUILDCONFIG.gn#L17-L44
        custom_toolchain = "//build/toolchain/linux/unbundle:default";
        host_toolchain = "//build/toolchain/linux/unbundle:default";
        # We only build those specific toolchains when we cross-compile, as native non-cross-compilations would otherwise
        # end up building much more things than they need to (roughly double the build steps and time/compute):
      }
      // lib.optionalAttrs (stdenv.buildPlatform != stdenv.hostPlatform) {
        host_toolchain = "//build/toolchain/linux/unbundle:host";
        v8_snapshot_toolchain = "//build/toolchain/linux/unbundle:host";
      }
      // {
        host_pkg_config = "${pkgsBuildBuild.pkg-config}/bin/pkg-config";
        pkg_config = "${pkgsBuildHost.pkg-config}/bin/${stdenv.cc.targetPrefix}pkg-config";

        # Don't build against a sysroot image downloaded from Cloud Storage:
        use_sysroot = false;
        # Because we use a different toolchain / compiler version:
        treat_warnings_as_errors = false;
        # We aren't compiling with Chrome's Clang (would enable Chrome-specific
        # plugins for enforcing coding guidelines, etc.):
        clang_use_chrome_plugins = false;
        # Disable symbols (they would negatively affect the performance of the
        # build since the symbols are large and dealing with them is slow):
        symbol_level = 0;
        blink_symbol_level = 0;

        # Google API key, see: https://www.chromium.org/developers/how-tos/api-keys
        # Note: The API key is for NixOS/nixpkgs use ONLY.
        # For your own distribution, please get your own set of keys.
        google_api_key = "AIzaSyDGi15Zwl11UNe6Y-5XW_upsfyw31qwZPI";

        # Optional features:
        use_gio = true;
        use_cups = cupsSupport;
      }
      // lib.optionalAttrs (packageName == "chromium") {
        # Enabling the Widevine here doesn't affect whether we can redistribute the chromium package.
        # Widevine in this drv is a bit more complex than just that. See Widevine patch somewhere above.
        enable_widevine = true;
      }
      // {
        # Provides the enable-webrtc-pipewire-capturer flag to support Wayland screen capture:
        rtc_use_pipewire = true;
        # Disable PGO because the profile data requires a newer compiler version (LLVM 14 isn't sufficient):
        chrome_pgo_phase = 0;
        clang_base_path = "${llvmCcAndBintools}";

        # TODO: remove opt-out of https://chromium.googlesource.com/chromium/src/+/main/docs/modules.md
        use_clang_modules = false;
      }
      // lib.optionalAttrs (versionRange "155" "157") {
        # https://chromium-review.googlesource.com/c/v8/v8/+/8365609
        v8_use_metagen_instance_types = false;
      }
      // lib.optionalAttrs (chromiumVersionAtLeast "157") {
        # https://chromium-review.googlesource.com/c/v8/v8/+/8524366
        v8_use_metagen = false;
      }
      // lib.optionalAttrs (chromiumVersionAtLeast "150") {
        # ERROR at //build/modules/BUILD.gn:80:23: Directory does not exist: /usr/include/
        #     system_headers += expand_directory("${sysroot}/${root_include_dir}", true)
        #                       ^------------------------------------------------------
        use_unified_system_module = false;
      }
      // {
        use_qt5 = false;
        use_qt6 = false;

        # LLVM < v21 does not support --warning-suppression-mappings yet:
        clang_warning_suppression_file = "";

        # To fix the build as we don't provide libffi_pic.a
        # (ld.lld: error: unable to find library -l:libffi_pic.a):
        use_system_libffi = true;
      }
      // lib.optionalAttrs (!chromiumVersionAtLeast "154") {
        # Use nixpkgs Rust compiler instead of the one shipped by Chromium.
        # Since M154 we instead copy our Rust into third_party/rust-toolchain for crubit.
        rust_sysroot_absolute = "${buildPackages.rustc}";
      }
      // {
        rust_bindgen_root = "${rustTools}";
        enable_rust = true;
        # While we technically don't need the cache-invalidation rustc_version provides, rustc_version
        # is still used in some scripts (e.g. build/rust/std/find_std_rlibs.py).
        rustc_version = rustcVersion;
      }
      // lib.optionalAttrs (!(stdenv.buildPlatform.canExecute stdenv.hostPlatform)) {
        # https://www.mail-archive.com/v8-users@googlegroups.com/msg14528.html
        arm_control_flow_integrity = "none";
      }
      // lib.optionalAttrs proprietaryCodecs {
        # enable support for the H.264 codec
        proprietary_codecs = true;
        enable_hangout_services_extension = true;
        ffmpeg_branding = "Chrome";
      }
      // lib.optionalAttrs stdenv.hostPlatform.isAarch64 {
        # Enable v4l2 video decoder for hardware acceleratation on aarch64:
        use_vaapi = false;
        use_v4l2_codec = true;
      }
      // {
        use_pulseaudio = true;
        link_pulseaudio = true;
      }
      // lib.optionalAttrs (versionRange "153" "155") {
        use_typescript_go = false;
        devtools_use_typescript_go = false;
      }
      // lib.optionalAttrs stdenv.hostPlatform.isRiscV64 {
        enable_swiftshader = false;
      }
      // lib.optionalAttrs ungoogled (lib.importTOML ./ungoogled-flags.toml)
      // (extraAttrs.gnFlags or { })
    );

    preConfigure =
      lib.optionalString (!isElectron) ''
        (
          cd third_party/node
          grep patch update_npm_deps | sh
        )
      ''
      # Our node_modules, unlike the tarball from chromium, includes @lit/reactive-element/development,
      # which causes a "error: TS2403: Subsequent variable declarations must have the same type" later in the build.
      # TypeScript is parsing both @lit/reactive-element/reactive-element.d.ts and @lit/reactive-element/development/reactive-element.d.ts,
      # but lit_reactive_element.patch only patches the former.
      + ''
        rm -r third_party/node/node_modules/@lit/reactive-element/development
      ''
      # Similarly, having @types/estree causes:
      # error TS2352: Conversion of type 'Node[]' to type 'TSPropertySignature[]' [...]
      + lib.optionalString (chromiumVersionAtLeast "148") ''
        rm -r third_party/node/node_modules/@types/estree
      ''
      + lib.optionalString (packageName == "chromedriver") ''
        npmRoot=third_party/chromium-bidi npmDeps=${npmDeps_chromium-bidi} npmConfigHook
      ''
      + lib.optionalString (chromiumVersionAtLeast "154") ''
        ${lib.getExe gnrt} gen --for-std "third_party/rust-toolchain/lib/rustlib/src/rust"
      '';

    configurePhase = ''
      runHook preConfigure

      # This is to ensure expansion of $out.
      libExecPath="${libExecPath}"
      ${python3.pythonOnBuildForHost}/bin/python3 build/linux/unbundle/replace_gn_files.py --system-libraries ${toString gnSystemLibraries}
      gn gen --args=${lib.escapeShellArg gnFlags} out/Release | tee gn-gen-outputs.txt

      # Fail if `gn gen` contains a WARNING.
      grep -o WARNING gn-gen-outputs.txt && echo "Found gn WARNING, exiting nix build" && exit 1

      runHook postConfigure
    '';

    env = {
      # Chromium expects nightly/bleeding edge rustc features to be available.
      # Our rustc in nixpkgs follows stable, but since bootstrapping rustc requires
      # nightly features too, we can (ab-)use RUSTC_BOOTSTRAP here as well to
      # enable those features in our stable builds.
      RUSTC_BOOTSTRAP = 1;

      # Mute some warnings that are enabled by default. This is useful because
      # our Clang is always older than Chromium's and the build logs have a size
      # of approx. 25 MB without this option (and this saves e.g. 66 %).
      NIX_CFLAGS_COMPILE =
        "-Wno-unknown-warning-option -Wno-unused-command-line-argument -Wno-shadow"
        # warning: '_LIBCPP_HARDENING_MODE' macro redefined [-Wmacro-redefined]
        # because of hardeningDisable = [ "strictflexarrays1" ];
        + lib.optionalString (chromiumVersionAtLeast "149") " -Wno-macro-redefined";

      BUILD_CC = "$CC_FOR_BUILD";
      BUILD_CXX = "$CXX_FOR_BUILD";
      BUILD_AR = "$AR_FOR_BUILD";
      BUILD_NM = "$NM_FOR_BUILD";
      BUILD_READELF = "$READELF_FOR_BUILD";
    }
    // lib.optionalAttrs (chromiumVersionAtLeast "150") {
      # [56385/56385] LINK ./chrome
      # FAILED: [code=1] chrome
      # /nix/store/[...]/bin/ld.lld: line 288: /nix/store/[...]/bin/ld.lld: Argument list too long
      NIX_LD_USE_RESPONSE_FILE = 1;
    };

    buildPhase =
      let
        buildCommand = target: ''
          TERM=dumb ninja -C "${buildPath}" -j$NIX_BUILD_CORES "${target}"
          bash -s << EOL
          (
            source remoting/host/installer/linux//installer.include
            PACKAGE=$packageName
            MENUNAME="Chromium"
            process_template chrome/app/resources/manpage.1.in "${buildPath}/chrome.1"
          )
          EOL
        '';
        targets = extraAttrs.buildTargets or [ ];
        commands = map buildCommand targets;
      in
      ''
        runHook preBuild
        ${lib.concatStringsSep "\n" commands}
        runHook postBuild
      '';

    postFixup = ''
      # Make sure that libGLESv2 and libvulkan are found by dlopen in both chromium binary and ANGLE libGLESv2.so.
      # libpci (from pciutils) is needed by dlopen in angle/src/gpu_info_util/SystemInfo_libpci.cpp
      for chromiumBinary in "$libExecPath/$packageName" "$libExecPath/libGLESv2.so"; do
        patchelf --set-rpath "${
          lib.makeLibraryPath [
            libGL
            vulkan-loader
            pciutils
          ]
        }:$(patchelf --print-rpath "$chromiumBinary")" "$chromiumBinary"
      done

      # replace bundled vulkan-loader
      rm "$libExecPath/libvulkan.so.1"
      ln -s -t "$libExecPath" "${lib.getLib vulkan-loader}/lib/libvulkan.so.1"
    '';

    passthru = {
      updateScript = ./update.mjs;
    }
    // lib.optionalAttrs (!isElectron) {
      inherit chromiumDeps npmDeps;
    };
  };

in
# Remove some extraAttrs we supplied to the base attributes already.
stdenv.mkDerivation (
  base
  // removeAttrs extraAttrs [
    "name"
    "gnFlags"
    "buildTargets"
  ]
  // {
    passthru = base.passthru // (extraAttrs.passthru or { });
  }
)
