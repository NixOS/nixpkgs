{
  backendStdenv,
  buildRedist,
  cuda_cudart,
  cudaAtLeast,
  cudaMajorMinorPatchVersion,
  cudaMajorVersion,
  lib,
  libcublas,
  libcublasmp,
  libcusolver,
  nccl,
}:
buildRedist (
  finalAttrs:
  let
    inherit (backendStdenv) cudaCapabilities;
    cusolvermpAtLeast = lib.versionAtLeast finalAttrs.version;
    cusolvermpOlder = lib.versionOlder finalAttrs.version;
    undersizedWorkspace =
      cusolvermpOlder "0.9" && lib.versionAtLeast cudaMajorMinorPatchVersion "13.2.1";
    incompatibleCuda =
      cudaMajorVersion == "13"
      && (
        lib.versionOlder cudaMajorMinorPatchVersion "13.0.2" || lib.versionOlder libcublas.version "13.1"
      );
    incompatibleNccl = lib.versionOlder nccl.version "2.29.2" || lib.versions.major nccl.version != "2";
  in
  {
    redistName = "cusolvermp";
    pname = "libcusolvermp";

    outputs = [
      "out"
      "dev"
      "include"
      "lib"
    ];

    buildInputs = [
      cuda_cudart
      libcublas
      libcusolver
      nccl
    ]
    # cuSOLVERMp links against cuBLASMp from 0.9.0.
    ++ lib.optionals (cusolvermpAtLeast "0.9") [ libcublasmp ];

    autoPatchelfIgnoreMissingDeps = [
      # Needs to be dynamically loaded as it depends on the hardware
      "libcuda.so.1"
    ];

    # https://docs.nvidia.com/cuda/cusolvermp/getting_started/index.html#hardware-and-software-requirements
    platformAssertions =
      let
        minCudaCapability = if cudaAtLeast "13.0" then "7.5" else "7.0";
      in
      [
        {
          message =
            "cuSOLVERMp for CUDA ${cudaMajorVersion} supports CUDA compute capabilities ${minCudaCapability} and newer"
            + " (found ${builtins.toJSON cudaCapabilities})";
          assertion = lib.all (lib.flip lib.versionAtLeast minCudaCapability) cudaCapabilities;
        }
        {
          message = "cuSOLVERMp requires NCCL, which is unavailable for this platform";
          assertion = nccl.meta.available;
        }
      ];

    meta = {
      description = "High-performance, distributed-memory, GPU-accelerated library that provides tools for solving dense linear systems and eigenvalue problems";
      longDescription = ''
        The NVIDIA cuSOLVERMp library is a high-performance, distributed-memory, GPU-accelerated library that provides
        tools for solving dense linear systems and eigenvalue problems.
      '';
      homepage = "https://developer.nvidia.com/cusolver";
      changelog = "https://docs.nvidia.com/cuda/cusolvermp/release_notes";

      # https://docs.nvidia.com/cuda/cusolvermp/release_notes/index.html
      # NOTE: The getting started page requires NCCL 2.29.2 or newer; we apply the requirement from 0.9.0, since that is
      # when cuSOLVERMp started depending on cuBLASMp 0.9.1 or newer, which requires it (see libcublasmp.nix).
      problems =
        lib.optionalAttrs (cusolvermpAtLeast "0.10" && incompatibleCuda) {
          incompatible-cuda = {
            kind = "broken";
            message = ''
              cuSOLVERMp ${finalAttrs.version} for CUDA 13 requires CUDA 13.0 Update 2 or newer with cuBLAS 13.1 or newer.
              Found CUDA ${cudaMajorMinorPatchVersion} with cuBLAS ${libcublas.version}.
            '';
          };
        }
        // lib.optionalAttrs (cusolvermpAtLeast "0.9" && incompatibleNccl) {
          incompatible-nccl = {
            kind = "broken";
            message = "cuSOLVERMp ${finalAttrs.version} requires NCCL >= 2.29.2 with libnccl.so.2 (found ${nccl.version}).";
          };
        }
        // lib.optionalAttrs (cusolvermpAtLeast "0.9" && lib.versionOlder libcublasmp.version "0.9.1") {
          incompatible-cublasmp = {
            kind = "broken";
            message = "cuSOLVERMp ${finalAttrs.version} requires cuBLASMp 0.9.1 or newer (found ${libcublasmp.version}).";
          };
        }
        // lib.optionalAttrs undersizedWorkspace {
          undersized-workspace = {
            kind = "broken";
            message =
              "cuSOLVERMp ${finalAttrs.version} under-reports device workspace sizes with cuSOLVER"
              + " from CUDA 13.2 Update 1 or newer (found ${cudaMajorMinorPatchVersion}).";
          };
        };
    };
  }
)
