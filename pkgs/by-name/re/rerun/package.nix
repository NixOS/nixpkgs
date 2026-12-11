{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  arrow-cpp,

  # nativeBuildInputs
  lld,
  llvmPackages,
  pkg-config,
  protobuf,
  python3,
  rustfmt,
  nasm,
  wasm-bindgen-cli_0_2_130,

  # buildInputs
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  aws-lc,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  aws-lc,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  freetype,
  glib,
  gtk3,
  libxkbcommon,
  openssl,
  vulkan-loader,
  # linux-only:
  udev,
  wayland,

  versionCheckHook,
  # passthru
  nix-update-script,
  python3Packages,
  # Expose features to the user for the wasm web viewer build
  # So he can easily override them
  # We omit the "analytics" feature because it is opt-out and not opt-in.
  # More information can be found in there README:
  # https://raw.githubusercontent.com/rerun-io/rerun/5a9794990c4903c088ad77174e65eb2573162d97/crates/utils/re_analytics/README.md
  buildWebViewerFeatures ? [
    "audio"
    "map_view"
  ],
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rerun";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.45.0";
=======
<<<<<<< HEAD
  version = "0.45.0";
=======
  version = "0.46.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.46.1";
=======
  version = "0.45.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "rerun-io";
    repo = "rerun";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3bOyKw0vo4G6yEnfhIYxI+G6Gyhz1EpcjstuBzpEoiw=";
=======
<<<<<<< HEAD
    hash = "sha256-3bOyKw0vo4G6yEnfhIYxI+G6Gyhz1EpcjstuBzpEoiw=";
=======
    hash = "sha256-c9/7GxmuBBW0BO7GBG5EsknGS0cOl4O6rTL5zvIyPzo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-c9/7GxmuBBW0BO7GBG5EsknGS0cOl4O6rTL5zvIyPzo=";
=======
    hash = "sha256-3bOyKw0vo4G6yEnfhIYxI+G6Gyhz1EpcjstuBzpEoiw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch =
    # The path in `build.rs` is wrong for some reason, so we patch it to make the passthru tests work
    ''
      substituteInPlace rerun_py/build.rs \
        --replace-fail \
          '"rerun_sdk/rerun_cli/rerun"' \
          '"rerun_sdk/rerun"'
    ''
    # cargo-auditable forwards `--config` to a `cargo metadata` call that runs from a different
    # directory, where the relative path doesn't resolve. Use an absolute path instead.
    + ''
      substituteInPlace scripts/build_web_viewer.py \
        --replace-fail \
          '"--config=.cargo/config.toml",' \
          'f"--config={WORKSPACE_ROOT / '"'"'.cargo/config.toml'"'"'}",'
    '';

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-xEgsFnhyCKn3h29Enu9bjShXS3e0+WOmOfhJNYfFY/E=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-xEgsFnhyCKn3h29Enu9bjShXS3e0+WOmOfhJNYfFY/E=";
=======
  cargoHash = "sha256-lzypf7iF16ohHzyfgJpfvi7EP0jBGZEyrbV+S0y7Cuo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-lzypf7iF16ohHzyfgJpfvi7EP0jBGZEyrbV+S0y7Cuo=";
=======
  cargoHash = "sha256-xEgsFnhyCKn3h29Enu9bjShXS3e0+WOmOfhJNYfFY/E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  cargoBuildFlags = [
    "--package"
    "rerun-cli"
    "--package"
    "rerun_c"
  ];
  cargoTestFlags = [
    "--package"
    "rerun-cli"
  ];
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "native_viewer"
    "web_viewer"
    "nasm"
  ];

  # Forward as a bash environment variable to the preBuild hook
  inherit buildWebViewerFeatures;

  # When web_viewer is compiled, the wasm webviewer first needs to be built
  # If this doesn't exist, the build will fail. More information: https://github.com/rerun-io/rerun/issues/6028
  # The command is taken from https://github.com/rerun-io/rerun/blob/0.42.0/pixi.toml#L231
  # Note that cargoBuildFeatures reference what buildFeatures is set to in stdenv.mkDerivation,
  # so that user can easily create an overlay to set cargoBuildFeatures to what he needs
  preBuild = ''
    if [[ " ''${cargoBuildFeatures[*]} " == *" web_viewer "* ]]; then
      # join the bash array into a comma-separated list for cargo's --features flag
      buildWebViewerFeaturesJoined=$(IFS=,; echo "''${buildWebViewerFeatures[*]}")
      echo "Features passed to the web viewer build: '$buildWebViewerFeaturesJoined'"
      echo "Building the wasm web viewer for rerun's web_viewer feature"
      # `--features` replaces re_viewer's default web features (`analytics,default_web`).
      # Always pass it (even empty) so that analytics does not get enabled.
      # The cargo setup hook exports `ZSTD_SYS_USE_PKG_CONFIG`, but pkg-config can't provide zstd
      # for wasm32-unknown-unknown. Unset it so that zstd-sys builds its vendored copy instead.
      env -u ZSTD_SYS_USE_PKG_CONFIG \
        python3 scripts/build_web_viewer.py --features "$buildWebViewerFeaturesJoined" --release -g
    else
      echo "web_viewer feature not enabled, skipping web viewer build."
    fi
  '';

  nativeBuildInputs = [
    # @SomeoneSerge: Upstream suggests `mold`, but I didn't get it to work
    lld

    pkg-config
    protobuf
    python3
    rustfmt
    nasm
    wasm-bindgen-cli_0_2_130
  ];

  # NOTE: Without setting these environment variables the web-viewer
  # preBuild step uses the nix wrapped CC which doesn't support
  # multiple targets including wasm32-unknown-unknown. These are taken
  # from the following issue discussion in the rust ring crate:
  # https://github.com/briansmith/ring/discussions/2581#discussioncomment-14096969
  env =
    let
      inherit (llvmPackages) clang-unwrapped;
      majorVersion = lib.versions.major clang-unwrapped.version;

      # resource dir + builtins from the unwrapped clang
      resourceDir = "${lib.getLib clang-unwrapped}/lib/clang/${majorVersion}";
      includeDir = "${lib.getLib llvmPackages.libclang}/lib/clang/${majorVersion}/include";
    in
    {
      CC_wasm32_unknown_unknown = lib.getExe clang-unwrapped;
      CFLAGS_wasm32_unknown_unknown = toString [
        "-isystem ${includeDir}"
        "-resource-dir ${resourceDir}"
      ];
    };

  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    aws-lc
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    aws-lc
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    freetype
    glib
    gtk3
    libxkbcommon
    openssl
    vulkan-loader
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    udev
    (lib.getLib wayland)
  ];

  propagatedBuildInputs = [ arrow-cpp ];

  addDlopenRunpaths = map (p: "${lib.getLib p}/lib") (
    lib.optionals stdenv.hostPlatform.isLinux [
      libxkbcommon
      vulkan-loader
      wayland
    ]
  );

  addDlopenRunpathsPhase = ''
    elfHasDynamicSection() {
        patchelf --print-rpath "$1" >& /dev/null
    }

    while IFS= read -r -d $'\0' path ; do
      elfHasDynamicSection "$path" || continue
      for dep in "''${addDlopenRunpaths[@]}" ; do
        patchelf "$path" --add-rpath "$dep"
      done
    done < <(
      for o in $(getAllOutputNames) ; do
        find "''${!o}" -type f -and "(" -executable -or -iname '*.so' ")" -print0
      done
    )
  '';

  postPhases = lib.optionals stdenv.hostPlatform.isLinux [ "addDlopenRunpathsPhase" ];

  postInstall = ''
    # Install C++ SDK components
    mkdir -p $dev/include
    cp -r $src/rerun_cpp/src/* $dev/include/

    # Install rerun_c library (built from Rust)
    if [ -f "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/librerun_c.a" ]; then
      cp "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/librerun_c.a" $out/lib/
    fi

    # Install CMake config files
    mkdir -p $dev/lib/cmake/rerun_sdk
    cp $src/rerun_cpp/CMakeLists.txt $dev/lib/cmake/rerun_sdk/
    cp $src/rerun_cpp/Config.cmake.in $dev/lib/cmake/rerun_sdk/
    cp $src/rerun_cpp/download_and_build_arrow.cmake $dev/lib/cmake/rerun_sdk/
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (python3Packages) rerun-sdk rerun-notebook;
    };
  };

  meta = {
    description = "Visualize streams of multimodal data. Fast, easy to use, and simple to integrate. Built in Rust using egui. Includes C++ SDK";
    homepage = "https://github.com/rerun-io/rerun";
    changelog = "https://github.com/rerun-io/rerun/blob/${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [
      GaetanLepage
      SomeoneSerge
    ];
    mainProgram = "rerun";
  };
})
