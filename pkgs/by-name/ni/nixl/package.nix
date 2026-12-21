{
  lib,
  stdenv,
  fetchFromGitHub,

  # nativeBuildInputs
  cmake,
  gitMinimal,
  meson,
  ninja,
  pkg-config,
  python3Packages,

  # buildInputs
  abseil-cpp,
  asio,
  aws-sdk-cpp,
  hiredis,
  hwloc,
  libaio,
  libevent,
  libfabric,
  liburing,
  numactl,
  rdma-core,
  taskflow,
  tomlplusplus,
  ucx,

  # passthru
  nix-update-script,

  config,
  cudaPackages,
  cudaSupport ? config.cudaSupport,
}:
let
  effectiveStdenv = if cudaSupport then cudaPackages.backendStdenv else stdenv;
in
effectiveStdenv.mkDerivation (finalAttrs: {
  pname = "nixl";
  version = "1.6.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "ai-dynamo";
    repo = "nixl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gDjfcwCapjK1ZIvFevYId1qZ7gLjlhIOtVcP43j4BWs=";
  };

  # Fix GDS plugin: Nix uses lib/ not lib64/
  postPatch = ''
    substituteInPlace src/plugins/cuda_gds/meson.build \
      --replace-fail "'/lib64'" "'/lib'"
  '';

  nativeBuildInputs = [
    cmake
    gitMinimal
    meson
    ninja
    pkg-config
    python3Packages.python
  ]
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_nvcc
  ];
  dontUseCmakeConfigure = true;

  buildInputs = [
    abseil-cpp
    asio
    aws-sdk-cpp
    hiredis
    hwloc
    libaio
    libevent
    libfabric
    liburing
    numactl
    rdma-core
    taskflow
    tomlplusplus
    ucx

    python3Packages.python
    # Using C++ header files, not Python import
    python3Packages.pybind11
  ]
  ++ lib.optionals cudaSupport (
    with cudaPackages;
    [
      cuda_cudart
      cuda_nvcc # crt/host_config.h; even though we include this in nativeBuildInputs, it's needed here too
      libcufile # cufile.h
    ]
    # libcuobjclient is only available on cuda>=13.1
    ++ lib.optionals (libcuobjclient.meta.available or false) [
      libcuobjclient
    ]
  );

  mesonFlags = [
    (lib.mesonOption "cudapath_lib" "${lib.getLib cudaPackages.cuda_cudart}/lib")
    (lib.mesonOption "gds_path" (lib.getInclude cudaPackages.cuda_cudart).outPath)

    # Disable -Werror to prevent false positives from stricter GCC 15 -Wmaybe-uninitialized
    (lib.mesonOption "werror" "false")
  ];

  passthru = {
    updateScript = nix-update-script { };

    # propagate the stdenv so that the python API can consume it directly
    stdenv = effectiveStdenv;

    pythonPackage = python3Packages.nixl;
  };

  meta = {
    description = "NVIDIA Inference Xfer Library";
    homepage = "https://github.com/ai-dynamo/nixl";
    changelog = "https://github.com/ai-dynamo/nixl/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = lib.platforms.all;
    broken = !cudaSupport;
  };
})
