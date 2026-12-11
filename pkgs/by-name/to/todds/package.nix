{
  lib,
  config,
  stdenv,
  fetchFromGitHub,

  # nativeBuildInputs
  cmake,
  ispc,
  ninja,
  pkg-config,
  cudaPackages,

  # buildInputs
  boost,
  fmt,
  onetbb,
  opencv,
  vectorscan,

  # tests
  versionCheckHook,

  # passthru
  nix-update-script,

  cudaSupport ? config.cudaSupport,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "todds";
  version = "0.4.1";

  patches = [ ./TBB-version.patch ];

  src = fetchFromGitHub {
    owner = "todds-encoder";
    repo = "todds";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-nyYFYym9ZZskkaTPV30+QavdqpvVopnIXXZC6zkeu7c=";
  };

  nativeBuildInputs = [
    cmake
    ispc
    ninja
    pkg-config
  ]
  ++ lib.optionals cudaSupport [
    (lib.getBin cudaPackages.cuda_nvcc)
  ];

  buildInputs = [
    boost
    fmt
    onetbb
    opencv
    vectorscan
  ]
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_cudart
  ];

  strictDeps = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CPU-based DDS encoder optimized for fast batch conversions with high encoding quality";
    homepage = "https://github.com/todds-encoder/todds";
    changelog = "https://github.com/todds-encoder/todds/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      adda
    ];
    mainProgram = "todds";
    platforms = lib.platforms.linux;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    broken = stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    broken = stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
