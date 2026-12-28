{
  backendStdenv,
  buildRedist,
  cudaAtLeast,
  cudaMajorMinorPatchVersion,
  cudaMajorVersion,
  lib,
  libcublas,
  nccl,
}:
buildRedist (
  finalAttrs:
  let
    inherit (backendStdenv) cudaCapabilities;
    cublasmpAtLeast = lib.versionAtLeast finalAttrs.version;
    incompatibleCuda =
      cudaMajorVersion == "13"
      && (
        lib.versionOlder cudaMajorMinorPatchVersion "13.0.2" || lib.versionOlder libcublas.version "13.1"
      );
    incompatibleNccl = lib.versionOlder nccl.version "2.29.2" || lib.versions.major nccl.version != "2";
  in
  {
    redistName = "cublasmp";
    pname = "libcublasmp";

    outputs = [
      "out"
      "dev"
      "include"
      "lib"
    ];

    # NOTE: cuBLASMp has not depended on NVSHMEM since 0.8.0:
    # https://docs.nvidia.com/cuda/cublasmp/release_notes/index.html
    buildInputs = [
      libcublas
      nccl
    ];

    autoPatchelfIgnoreMissingDeps = [
      "libcuda.so.1"
    ];

    # https://docs.nvidia.com/cuda/cublasmp/getting_started/index.html#hardware-and-software-requirements
    platformAssertions =
      let
        minCudaCapability = if cudaAtLeast "13.0" then "7.5" else "7.0";
      in
      [
        {
          message =
            "cuBLASMp for CUDA ${cudaMajorVersion} supports CUDA compute capabilities ${minCudaCapability} and newer"
            + " (found ${builtins.toJSON cudaCapabilities})";
          assertion = lib.all (lib.flip lib.versionAtLeast minCudaCapability) cudaCapabilities;
        }
        {
          message = "cuBLASMp requires NCCL, which is unavailable for this platform";
          assertion = nccl.meta.available;
        }
      ];

    meta = {
      description = "High-performance, multi-process, GPU-accelerated library for distributed basic dense linear algebra";
      longDescription = ''
        NVIDIA cuBLASMp is a high-performance, multi-process, GPU-accelerated library for distributed basic dense linear
        algebra.

        cuBLASMp is compatible with 2D block-cyclic data layout and provides PBLAS-like C APIs.
      '';
      homepage = "https://docs.nvidia.com/cuda/cublasmp";
      changelog = "https://docs.nvidia.com/cuda/cublasmp/release_notes";
      license = lib.licenses.nvidiaMath_sdk_sla;

      # NOTE: The requirement was raised to NCCL 2.29.2 when cuBLASMp 0.8.0 replaced NVSHMEM with NCCL symmetric memory:
      # https://web.archive.org/web/20260215220513/https://docs.nvidia.com/cuda/cublasmp/getting_started/index.html
      problems =
        lib.optionalAttrs (cublasmpAtLeast "0.12" && incompatibleCuda) {
          incompatible-cuda = {
            kind = "broken";
            message = ''
              cuBLASMp ${finalAttrs.version} for CUDA 13 requires CUDA 13.0 Update 2 or newer with cuBLAS 13.1 or newer.
              Found CUDA ${cudaMajorMinorPatchVersion} with cuBLAS ${libcublas.version}.
            '';
          };
        }
        // lib.optionalAttrs (cublasmpAtLeast "0.8" && incompatibleNccl) {
          incompatible-nccl = {
            kind = "broken";
            message = "cuBLASMp ${finalAttrs.version} requires NCCL >= 2.29.2 with libnccl.so.2 (found ${nccl.version}).";
          };
        };
    };
  }
)
