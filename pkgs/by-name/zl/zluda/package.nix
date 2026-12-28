{
  lib,
  fetchFromGitHub,
  rocmPackages,
  pkg-config,
  python3,
  cargo,
  rustc,
  cmake,
  clang,
  sqlite,
  zlib,
  zstd,
  libxml2,
  libedit,
  rustPlatform,
  stdenv,
  fetchpatch,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zluda";
  version = "6";

  src = fetchFromGitHub {
    owner = "vosen";
    repo = "ZLUDA";
    rev = "v${finalAttrs.version}";
    hash = "sha256-5+ip6YGIgGH892UzcP/3vHoxRD0YpUNTkryNDg9gojs=";
    fetchSubmodules = true;
    fetchLFS = true;
  };

  patches = [
    (fetchpatch {
      url = "https://github.com/vosen/ZLUDA/commit/d14b65b8ee8f766d2469080bcd0ee4a0c60ae0a9.patch";
      hash = "sha256-K+cXAwmULHVMDkvydojkjXxxCurOEeI2h8VQsM4+ANI=";
    })
  ];

  buildInputs = [
    rocmPackages.clr
    rocmPackages.miopen
    rocmPackages.rocm-smi
    rocmPackages.rocsparse
    rocmPackages.rocsolver
    rocmPackages.rocblas
    rocmPackages.hipblas
    rocmPackages.hipblaslt
    rocmPackages.rocm-cmake
    rocmPackages.hipfft
    sqlite
    zlib
    zstd
    libxml2
    libedit
  ];

  nativeBuildInputs = [
    pkg-config
    python3
    cargo
    rustc
    cmake
    clang
  ];

  cargoHash = "sha256-q5DagH0USWZNni0UrwHzeHe4LpaOCHU0ffOek7PUz50=";

  # Tests require a GPU and segfault in the sandbox
  doCheck = false;

  # xtask doesn't support passing --target, but nix hooks expect the folder structure from when it's set
  env.CARGO_BUILD_TARGET = stdenv.hostPlatform.rust.cargoShortTarget;

  preConfigure = ''
    # disable test written for windows only: https://github.com/vosen/ZLUDA/blob/774f4bcb37c39f876caf80ae0d39420fa4bc1c8b/zluda_inject/tests/inject.rs#L55
    rm zluda_inject/tests/inject.rs
  '';

  buildPhase = ''
    runHook preBuild
    cargo xtask --release
    runHook postBuild
  '';

  preInstall = ''
    mkdir -p $out/lib/
    find target/release/ -maxdepth 1 -type l -name '*.so*' -exec \
      cp --recursive --no-clobber --target-directory=$out/lib/ {} +
  '';

  meta = {
    description = "CUDA on non-Nvidia GPUs";
    homepage = "https://github.com/vosen/ZLUDA";
    changelog = "https://github.com/vosen/ZLUDA/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    maintainers = [
      lib.maintainers.errnoh
    ];
  };
})
