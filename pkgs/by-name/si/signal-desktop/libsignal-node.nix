{
  lib,
  stdenv,
  rustPlatform,
  protobuf,
  clang,
  gitMinimal,
  cmake,
  boringssl,
  fetchFromGitHub,
  python3,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "libsignal-node";
  version = "0.109.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "signalapp";
    repo = "libsignal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m7gul7wLD0pD+zniaFJPDhAj3LAe7UIejWrGGlJD4HQ=";
  };

  cargoHash = "sha256-3zwL5rewR8bUwlEcqOPiOCgSW13AmLWrfr8rrvMyM6E=";

  nativeBuildInputs = [
    python3
    protobuf
    clang
    gitMinimal
    cmake
    rustPlatform.bindgenHook
  ];

  env = {
    # Used by the macOS linker to set the library version.
    npm_package_version = finalAttrs.version;
    BORING_BSSL_INCLUDE_PATH = "${boringssl.dev}/include";
    BORING_BSSL_PATH = boringssl;
    NIX_LDFLAGS = if stdenv.hostPlatform.isDarwin then "-lc++" else "-lstdc++";
  };

  patches = [
    # The path remapper scans ~/.cargo/registry/src, which is missing with vendored crates.
    ./dont-strip-absolute-paths.patch
  ];
  postPatch = ''
    substituteInPlace node/build_node_bridge.py \
      --replace-fail "objcopy = shutil.which(f'{cargo_arch}-linux-gnu-objcopy') or 'objcopy'" \
                     "objcopy = os.getenv('OBJCOPY', 'objcopy')"
  ''
  + lib.optionalString boringssl.passthru.isShared ''
    substituteInPlace $cargoDepsCopy/*/boring-sys-*/build/main.rs \
      --replace-fail "cargo:rustc-link-lib=static=crypto" "cargo:rustc-link-lib=dylib=crypto" \
      --replace-fail "cargo:rustc-link-lib=static=ssl" "cargo:rustc-link-lib=dylib=ssl"
  '';

  buildPhase = ''
    runHook preBuild

    pushd node
    python3 build_node_bridge.py --node-arch ${stdenv.hostPlatform.node.arch}
    popd

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r node/platform/${stdenv.hostPlatform.node.platform}/prebuilds "$out/lib"
    runHook postInstall
  '';
})
