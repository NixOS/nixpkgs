{
  backendStdenv,
  buildRedist,
  cuda_cudart,
  lib,
  libcublas,
  libcurand,
  libcusolver,
  libcusolvermp,
  libcutensor,
  nccl,
}:
buildRedist (
  finalAttrs:
  let
    inherit (backendStdenv) cudaCapabilities;
    cuquantumAtLeast = lib.versionAtLeast finalAttrs.version;
    # https://docs.nvidia.com/cuda/cuquantum/26.12.0/getting-started/index.html#cutensornet-distributed-decomposition-deps-label
    # https://docs.nvidia.com/cuda/cuquantum/26.11.0/getting-started/index.html#cutensornet-distributed-decomposition-deps-label
    series = lib.versions.majorMinor finalAttrs.version;
    cutensorMinor = if cuquantumAtLeast "26.12" then "2.9" else "2.8";
    cutensorTooOld = cuquantumAtLeast "26.09" && lib.versionOlder libcutensor.version cutensorMinor;
    checkDistributed =
      libcusolvermp.meta.available
      && nccl.meta.available
      && lib.elem series [
        "26.09"
        "26.11"
        "26.12"
      ];
    wrongTensorMinor = lib.versions.majorMinor libcutensor.version != cutensorMinor;
    solverMin = if series == "26.12" then "0.10.0" else "0.9.1";
    solverMax = if series == "26.12" then "0.11.0" else "0.10.0";
    wrongSolver =
      lib.versionOlder libcusolvermp.version solverMin
      || lib.versionAtLeast libcusolvermp.version solverMax;
    wrongNccl = lib.versionOlder nccl.version "2.29" || lib.versionAtLeast nccl.version "3";
  in
  {
    redistName = "cuquantum";
    pname = "cuquantum";

    outputs = [
      "out"
      "dev"
      "include"
      "lib"
      "static"
    ];

    buildInputs = [
      cuda_cudart
      libcublas
      libcurand
      libcusolver
      libcutensor
    ];

    # libcutensornet dlopens libcusolverMp and libnccl for its (experimental) distributed tensor decompositions; the
    # libcutensorMp it also dlopens is found through libcutensor's entry in the runpath.
    # https://docs.nvidia.com/cuda/cuquantum/latest/getting-started/index.html#dependencies
    appendRunpaths =
      lib.optionals (cuquantumAtLeast "26.09" && libcusolvermp.meta.available) [
        "${lib.getLib libcusolvermp}/lib" # libcusolverMp.so.%s
      ]
      ++ lib.optionals (cuquantumAtLeast "26.09" && nccl.meta.available) [
        "${lib.getLib nccl}/lib" # libnccl.so.%s
      ];

    autoPatchelfIgnoreMissingDeps = [
      "libnvidia-ml.so.1"
    ];

    # https://docs.nvidia.com/cuda/cuquantum/latest/getting-started/index.html#dependencies
    platformAssertions = [
      {
        message = "cuQuantum supports CUDA compute capabilities 7.5 and newer (found ${builtins.toJSON cudaCapabilities})";
        assertion = lib.all (lib.flip lib.versionAtLeast "7.5") cudaCapabilities;
      }
    ];

    meta = {
      description = "Set of high-performance libraries and tools for accelerating quantum computing simulations at both the circuit and device level by orders of magnitude";
      longDescription = ''
        NVIDIA cuQuantum SDK is a set of high-performance libraries and tools for accelerating quantum computing
        simulations at both the circuit and device level by orders of magnitude.
      '';
      homepage = "https://developer.nvidia.com/cuquantum-sdk";
      changelog = "https://docs.nvidia.com/cuda/cuquantum/latest/cuquantum-sdk-release-notes.html";

      problems =
        lib.optionalAttrs cutensorTooOld {
          incompatible-cutensor = {
            kind = "broken";
            message = "cuQuantum ${finalAttrs.version} requires cuTENSOR ${cutensorMinor}.0 or newer (found ${libcutensor.version}).";
          };
        }
        // lib.optionalAttrs (checkDistributed && !cutensorTooOld && wrongTensorMinor) {
          incompatible-distributed-cutensor = {
            kind = "broken";
            message = "cuTensorNet distributed QR and SVD require cuTENSOR ${cutensorMinor}.x (found ${libcutensor.version}).";
          };
        }
        // lib.optionalAttrs (checkDistributed && wrongSolver) {
          incompatible-cusolvermp = {
            kind = "broken";
            message = ''
              cuTensorNet distributed QR and SVD require cuSOLVERMp >= ${solverMin} and < ${solverMax}.
              This CUDA package set supplies cuSOLVERMp ${libcusolvermp.version}.
            '';
          };
        }
        // lib.optionalAttrs (checkDistributed && wrongNccl) {
          incompatible-nccl = {
            kind = "broken";
            message = "cuTensorNet distributed QR and SVD require NCCL >= 2.29 and < 3 (found ${nccl.version}).";
          };
        };
    };
  }
)
