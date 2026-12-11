{
  _cuda,
  callPackage,
  config,
  lib,
}:
let
  # NOTE: We cannot use backendStdenv.hostPlatform for the same reason we cannot use
  # backendStdenv.hasJetsonCudaCapability (see below).
  hostPlatform = callPackage ({ stdenv }: stdenv.hostPlatform) { };

  # NOTE: We cannot use backendStdenv.hasJetsonCudaCapability because backendStdenv asserts the requested capabilities
  # are supported by its CUDA version. Doing so would cause evaluation of every package set to fail when any package
  # set does not support the requested capabilities, since the manifests of each package set are compared against
  # those of the default package set. The default capabilities never include Jetson capabilities.
  hasJetsonCudaCapability = _cuda.lib._cudaCapabilitiesIncludeJetson (config.cudaCapabilities or [ ]);

  mkCudaPackages =
    manifestVersions:
    callPackage ../development/cuda-modules {
      manifests = _cuda.lib.selectManifests manifestVersions;
    };

  # NOTE:
  # The manifests are largely the same except for:
  # - TensorRT:
  #   - linux-x86_64 is generally the best supported and can use the latest release
  #   - linux-sbsa (server ARM, Jetson Thor, and Jetson Orin from CUDA 13.2) comes in second; NVIDIA dropped support for
  #     CUDA 12 with 10.13.2 (there is no 10.13.1), so we use 10.13.0 for all CUDA 12 releases.
  #   - linux-aarch64 (pre-Thor Jetson) is historically least supported; we use the latest release available.
  #   - TensorRT 11.x has no linux-sbsa build for CUDA 12. Jetson devices use TensorRT 10.x with CUDA 12 and CUDA 13.0
  #     and 13.1, 11.1.0 with CUDA 13.3, and the JetPack 7.2.2+ release 11.4.1 with CUDA 13.2 Update 2
  #     and CUDA 13.4 Update 1 or later.
  # - cublas: a package set selects a standalone release only when it is a newer patch release of the cuBLAS shipped
  #   with its CUDA release (same major and minor version); evaluation fails otherwise, so drop or update the pin when
  #   updating CUDA. libcublas uses it on every platform with a build: standalone releases have no linux-aarch64
  #   (pre-Thor Jetson) builds, so those use CUDA's. As of writing:
  #   - CUDA 12.8 (cuBLAS 12.8.5.5), 12.9 (12.9.2.10), 13.0 (13.1.1.3), 13.2 (13.4.1.3), 13.3 (13.6.0.2), and 13.4
  #     (13.8.0.4): standalone 12.8.5.7, 12.9.3.13, 13.1.2.11, 13.4.3.11, 13.6.3.23, and 13.8.2.12.
<<<<<<< HEAD
<<<<<<< HEAD
  #   - CUDA 13.5 (13.10.0.20): standalone 13.10.1.6.
  #   - CUDA 12.6 and 13.1: no newer standalone release (13.2.2.2 is the same as CUDA 13.1's).
=======
<<<<<<< HEAD
  #   - CUDA 13.5 (13.10.0.20): standalone 13.10.1.6.
  #   - CUDA 12.6 and 13.1: no newer standalone release (13.2.2.2 is the same as CUDA 13.1's).
=======
  #   - CUDA 12.6, 13.1, and 13.5: no newer standalone release (13.2.2.2 is the same as CUDA 13.1's, and CUDA 13.5
  #     Update 1 ships 13.11.0.59).
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  #   - CUDA 12.6, 13.1, and 13.5: no newer standalone release (13.2.2.2 is the same as CUDA 13.1's, and CUDA 13.5
  #     Update 1 ships 13.11.0.59).
=======
  #   - CUDA 13.5 (13.10.0.20): standalone 13.10.1.6.
  #   - CUDA 12.6 and 13.1: no newer standalone release (13.2.2.2 is the same as CUDA 13.1's).
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # - cublasdx (MathDx): 25.06.1 is the last release for CUDA 12, and 26.x requires CUDA 13.
  # - cudnn:
  #   - NVIDIA dropped linux-aarch64 (pre-Thor Jetson) support for CUDA 12 after 9.20.0, so we keep 9.20.0 for Jetson with
  #     CUDA 12, and use the latest release everywhere else.
  #   - Jetson Orin is supported with CUDA 13 only from CUDA 13.2, when it moved to linux-sbsa.
  # - cusolvermp: cuTensorNet 26.11 checks for cuSOLVERMp >= 0.9.1 and < 0.10.0 at runtime. Both versions use
  #   libcusolverMp.so.0, so use 0.9.1 throughout each package set.
  # - cusparselt:
  #   - 0.7.0 requires CUDA 12.8 or newer, so we keep 0.6.3 for CUDA 12.6.
  #   - 0.8.x supports CUDA 12.9 and newer, so we keep 0.7.1 for CUDA 12.8.
  #   - NVIDIA dropped CUDA 12 support with 0.9.0, so we keep 0.8.1 for CUDA 12.9.
  # - nvidia-driver: only provides cuda_compat, which left the CUDA manifest with CUDA 13.4. We use the latest driver
  #   release built for each CUDA release. Older CUDA releases keep the cuda_compat from their CUDA manifest.

  cudaPackages_12_6 = mkCudaPackages {
    cublasdx = "25.06.1";
    cublasmp = "0.11.0";
    cuda = "12.6.3";
    cudnn = if hasJetsonCudaCapability then "9.20.0" else "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.6.3";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt =
      if hasJetsonCudaCapability then
        "10.7.0"
      else if hostPlatform.isAarch64 then
        "10.13.0"
      else
        "11.5.0";
  };

  cudaPackages_12_8 = mkCudaPackages {
    cublas = "12.8.5";
    cublasdx = "25.06.1";
    cublasmp = "0.11.0";
    cuda = "12.8.2";
    cudnn = if hasJetsonCudaCapability then "9.20.0" else "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.7.1";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt =
      if hasJetsonCudaCapability then
        "10.7.0"
      else if hostPlatform.isAarch64 then
        "10.13.0"
      else
        "11.5.0";
  };

  cudaPackages_12_9 = mkCudaPackages {
    cublas = "12.9.3";
    cublasdx = "25.06.1";
    cublasmp = "0.11.0";
    cuda = "12.9.2";
    cudnn = if hasJetsonCudaCapability then "9.20.0" else "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.8.1";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt =
      if hasJetsonCudaCapability then
        "10.7.0"
      else if hostPlatform.isAarch64 then
        "10.13.0"
      else
        "11.5.0";
  };

  cudaPackages_13_0 = mkCudaPackages {
    cublas = "13.1.2";
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.0.3";
    cudnn = "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.10.0";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt = if hasJetsonCudaCapability then "10.16.1" else "11.5.0";
  };

  cudaPackages_13_1 = mkCudaPackages {
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.1.2";
    cudnn = "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.10.0";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt = if hasJetsonCudaCapability then "10.16.1" else "11.5.0";
  };

  cudaPackages_13_2 = mkCudaPackages {
    cublas = "13.4.3";
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.2.2";
    cudnn = "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.10.0";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt = if hasJetsonCudaCapability then "11.4.1" else "11.5.0";
  };

  cudaPackages_13_3 = mkCudaPackages {
    cublas = "13.6.3";
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.3.1";
    cudnn = "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.10.0";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt = if hasJetsonCudaCapability then "11.1.0" else "11.5.0";
  };

  cudaPackages_13_4 = mkCudaPackages {
    cublas = "13.8.2";
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.4.3";
    cudnn = "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.10.0";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvidia-driver = "615.71.10";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt = if hasJetsonCudaCapability then "11.4.1" else "11.5.0";
  };

  cudaPackages_13_5 = mkCudaPackages {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    cublas = "13.10.1";
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.5.0";
<<<<<<< HEAD
=======
=======
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.5.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.5.1";
=======
    cublas = "13.10.1";
    cublasdx = "26.10.0";
    cublasmp = "0.11.0";
    cuda = "13.5.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    cudnn = "9.28.1";
    cudss = "1.0.0";
    cuquantum = "26.11.0";
    cusolvermp = "0.9.1";
    cusparselt = "0.10.0";
    cutensor = "2.8.1";
    nppplus = "0.10.0";
    nvcomp = "6.0.0";
    nvidia-driver = "620.70.06";
    nvjpeg2000 = "0.12.0";
    nvpl = "26.10";
    nvtiff = "0.9.0";
    tensorrt = if hasJetsonCudaCapability then "11.4.1" else "11.5.0";
  };
in
{
  inherit
    cudaPackages_12_6
    cudaPackages_12_8
    cudaPackages_12_9
    cudaPackages_13_0
    cudaPackages_13_1
    cudaPackages_13_2
    cudaPackages_13_3
    cudaPackages_13_4
    cudaPackages_13_5
    ;
}
