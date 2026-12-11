{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchFromGitLab,
  fetchpatch,
  git-unroll,
  buildPythonPackage,
  python,
  runCommand,
  writeShellScript,
  config,
  cudaSupport ? config.cudaSupport,
  cudaPackages,
  autoAddDriverRunpath,
  effectiveMagma ?
    if cudaSupport then
      magma-cuda-static.override { inherit cudaPackages; }
    else if rocmSupport then
      magma-hip
    else
      magma,
  magma,
  magma-hip,
  magma-cuda-static,
  # Use the system NCCL as long as we're targeting CUDA on a supported platform.
  useSystemNccl ? (cudaSupport && cudaPackages.nccl.meta.available || rocmSupport),
  # Link libnccl.so dynamically by default (like the PyPI and NGC builds), so that extensions
  # linking NCCL themselves (e.g. DeepEP) share the same NCCL instance as torch.
  useStaticNccl ? false,
  withNvshmem ? (cudaSupport && cudaPackages.libnvshmem.meta.available),
  withCusparselt ? (cudaSupport && cudaPackages.libcusparse_lt.meta.available),
  withCufile ? (cudaSupport && cudaPackages.libcufile.meta.available),
  withTensorboard ? false,
  MPISupport ? false,
  mpi,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # c10d's UCC process group (ProcessGroupUCC)
  uccSupport ? false,
  ucc,
  ucx,
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildDocs ? false,
  targetPackages,

  # tests.cudaAvailable:
  callPackage,

  # build-system
  cmake,
  ninja,
  numpy,
  packaging,
  pyyaml,
  scikit-build-core,
  six,

  # nativeBuildInputs
  symlinkJoin,
  which,
  pybind11,
  pkg-config,
  removeReferencesTo,
  rdma-core,

  # buildInputs
  apple-sdk_26,
  openssl,
  numactl,
  llvmPackages,

  # dependencies
  filelock,
  fsspec,
  jinja2,
  networkx,
  setuptools,
  sympy,
  typing-extensions,

  binutils,
  hypothesis,
  psutil,
  # ROCm build and `torch.compile` requires `triton`
  tritonSupport ? (lib.meta.availableOn stdenv.hostPlatform triton),
  triton,

  # TODO: 1. callPackage needs to learn to distinguish between the task
  #          of "asking for an attribute from the parent scope" and
  #          the task of "exposing a formal parameter in .override".
  # TODO: 2. We should probably abandon attributes such as `torchWithCuda` (etc.)
  #          as they routinely end up consuming the wrong arguments\
  #          (dependencies without cuda support).
  #          Instead we should rely on overlays and nixpkgsFun.
  # (@SomeoneSerge)
  _tritonEffective ? if cudaSupport then triton-cuda.override { inherit cudaPackages; } else triton,
  triton-cuda,

  # Disable MKLDNN on aarch64-darwin, it negatively impacts performance,
  # this is also what official pytorch build does
  mklDnnSupport ? !stdenv.hostPlatform.isDarwin,

  # virtual pkg that consistently instantiates blas across nixpkgs
  # See https://github.com/NixOS/nixpkgs/pull/83888
  blas,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  # Use the NVIDIA Performance Libraries for BLAS and LAPACK instead of `blas`.
  nvplSupport ? false,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # Use the NVIDIA Performance Libraries for BLAS and LAPACK instead of `blas`.
  nvplSupport ? false,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # dependencies for torch.utils.tensorboard
  pillow,
  tensorboard,
  protobuf,

  # ROCm dependencies
  rocmSupport ? config.rocmSupport,
  rocmPackages,
  gpuTargets ? [ ],

  vulkanSupport ? false,
  vulkan-headers,
  vulkan-loader,
  shaderc,
}:

let
  inherit (lib)
    attrsets
    lists
    strings
    trivial
    ;
  inherit (cudaPackages) cudnn flags nccl;

  triton = throw "python3Packages.torch: use _tritonEffective instead of triton to avoid divergence";

  setBool = v: if v then "1" else "0";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  blasProvider = if nvplSupport then cudaPackages.nvpl_blas else blas.provider;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  blasProvider = if nvplSupport then cudaPackages.nvpl_blas else blas.provider;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Compiler and build tool used at runtime by torch.compile and torch.utils.cpp_extension
  cxx = lib.getExe' targetPackages.stdenv.cc "${targetPackages.stdenv.cc.targetPrefix}c++";
  ninjaExe = lib.getExe targetPackages.ninja;

  # https://github.com/pytorch/pytorch/blob/v2.11.0/torch/utils/cpp_extension.py#L2569-L2572
  supportedTorchCudaCapabilities =
    let
      real = [
        "3.5"
        "3.7"
        "5.0"
        "5.2"
        "5.3"
        "6.0"
        "6.1"
        "6.2"
        "7.0"
        "7.2"
        "7.5"
        "8.0"
        "8.6"
        "8.7"
        "8.9"
        "9.0"
        "9.0a"
        "10.0"
        "10.0a"
        "10.3"
        "10.3a"
        "11.0"
        "11.0a"
        "12.0"
        "12.0a"
        "12.1"
        "12.1a"
      ];
      ptx = lists.map (x: "${x}+PTX") real;
    in
    real ++ ptx;

  # NOTE: The lists.subtractLists function is perhaps a bit unintuitive. It subtracts the elements
  #   of the first list *from* the second list. That means:
  #   lists.subtractLists a b = b - a

  # For CUDA
  supportedCudaCapabilities = lists.intersectLists flags.cudaCapabilities supportedTorchCudaCapabilities;
  unsupportedCudaCapabilities = lists.subtractLists supportedCudaCapabilities flags.cudaCapabilities;

  isCudaJetson = cudaSupport && cudaPackages.flags.isJetsonBuild;

  # Use trivial.warnIf to print a warning if any unsupported GPU targets are specified.
  gpuArchWarner =
    supported: unsupported:
    trivial.throwIf (supported == [ ]) (
      "No supported GPU targets specified. Requested GPU targets: "
      + strings.concatStringsSep ", " unsupported
    ) supported;

  # Create the gpuTargetString.
  gpuTargetString = strings.concatStringsSep ";" (
    if gpuTargets != [ ] then
      # If gpuTargets is specified, it always takes priority.
      gpuTargets
    else if cudaSupport then
      gpuArchWarner supportedCudaCapabilities unsupportedCudaCapabilities
    else if rocmSupport then
      lib.lists.subtractLists [
        # Remove RDNA1 gfx101x archs from default ROCm support list to avoid
        # use of undeclared identifier 'CK_BUFFER_RESOURCE_3RD_DWORD'
        # TODO: Retest after ROCm 6.4 or torch 2.8
        "gfx1010"
        "gfx1012"
      ] rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets
    else
      throw "No GPU targets specified"
  );

  # Use vendored CK as header only dep if rocmPackages' CK doesn't properly support targets
  vendorComposableKernel = rocmSupport && !rocmPackages.composable_kernel.anyMfmaTarget;

  rocmtoolkit_joined = symlinkJoin {
    name = "rocm-merged";

    paths =
      with rocmPackages;
      [
        rocm-core
        clr
        rccl
        miopen
        aotriton
        rocrand
        rocblas
        rocsparse
        hipsparse
        rocthrust
        rocprim
        hipcub
        roctracer
        rocfft
        rocsolver
        hipfft
        hiprand
        hipsolver
        hipblas-common
        hipblas
        hipblaslt
        rocminfo
        rocm-comgr
        rocm-device-libs
        rocm-runtime
        rocm-smi
        clr.icd
        hipify
        rocprofiler-sdk
        rocprofiler-sdk.dev
        amdsmi
      ]
      ++ lib.optionals (!vendorComposableKernel) [
        composable_kernel
      ];

    # Fix `setuptools` not being found
    postBuild = ''
      rm -rf $out/nix-support
    '';
  };

  brokenConditions = attrsets.filterAttrs (_: cond: cond) {
    "CUDA and ROCm are mutually exclusive" = cudaSupport && rocmSupport;
    "CUDA is not targeting Linux" = cudaSupport && !stdenv.hostPlatform.isLinux;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "UCC is not available on the host platform" =
      uccSupport && !lib.meta.availableOn stdenv.hostPlatform ucc;
    "NVPL is not available on the host platform" =
      nvplSupport && !lib.meta.availableOn stdenv.hostPlatform cudaPackages.nvpl_blas;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "Unsupported CUDA version" =
      cudaSupport
      && !(builtins.elem cudaPackages.cudaMajorVersion [
        "11"
        "12"
        "13"
      ]);
    "MPI cudatoolkit does not match cudaPackages.cudatoolkit" =
      MPISupport && cudaSupport && (mpi.cudatoolkit != cudaPackages.cudatoolkit);
    # This used to be a deep package set comparison between cudaPackages and
    # effectiveMagma.cudaPackages, making torch too strict in cudaPackages.
    # In particular, this triggered warnings from cuda's `aliases.nix`
    "Magma cudaPackages does not match cudaPackages" =
      cudaSupport
      && (effectiveMagma.cudaPackages.cudaMajorMinorVersion != cudaPackages.cudaMajorMinorVersion);
    "Triton cudaPackages does not match cudaPackages" =
      cudaSupport
      && (_tritonEffective.cudaPackages.cudaMajorMinorVersion != cudaPackages.cudaMajorMinorVersion);
  };

  unroll-src = writeShellScript "unroll-src" ''
    echo "{
      version,
      fetchFromGitLab,
      fetchFromGitHub,
      runCommand,
    }:
    assert version == "'"'$1'"'";"
    ${lib.getExe git-unroll} https://github.com/pytorch/pytorch v$1
    echo
    echo "# Update using: unroll-src [version]"
  '';

  stdenv' = if cudaSupport then cudaPackages.backendStdenv else stdenv;
in
let
  # From here on, `stdenv` shall be `stdenv'`.
  stdenv = stdenv';
in
buildPythonPackage.override { inherit stdenv; } (finalAttrs: {
  pname = "torch";
  # Don't forget to update torch-bin to the same version.
  version = "2.15.0";
  pyproject = true;

  outputs = [
    "out" # output standard python package
    "dev" # output libtorch headers
    "lib" # output libtorch libraries
    "cxxdev" # propagated deps for the cmake consumers of torch
  ];
  cudaPropagateToOutput = "cxxdev";

  src = callPackage ./src.nix {
    inherit
      fetchFromGitHub
      fetchFromGitLab
      runCommand
      ;
    inherit (finalAttrs)
      version
      ;
  };

  patches = [
    ./clang19-template-warning.patch
  ]
  ++ lib.optionals cudaSupport [
    ./fix-cmake-cuda-toolkit.patch

    # Let CMake find CUPTI through the variables we export in `preConfigure`, so that the
    # `CUDA::cupti` target kineto requires gets defined
    ./forward-cupti-env-vars.patch

    ./nvtx3-hpp-path-fix.patch

    # Don't emit both `sm_103` and `sm_103f` gencode flags, which nvcc rejects:
    # https://github.com/pytorch/pytorch/pull/187006
    (fetchpatch {
      name = "avoid-duplicate-sm_103-codegen.patch";
      url = "https://github.com/pytorch/pytorch/commit/94079bfd49e1d8a458a8d7714a8bf7379bba947a.patch";
      hash = "sha256-PFj8RihqeKTAogoCt59ikTbQ8wwpPJvUXGFlpBs8gE0=";
    })
  ]
<<<<<<< HEAD
<<<<<<< HEAD
  ++ lib.optionals (lib.getName blas.provider == "mkl") [
=======
<<<<<<< HEAD
  ++ lib.optionals (lib.getName blas.provider == "mkl") [
=======
  ++ lib.optionals (lib.getName blasProvider == "mkl") [
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  ++ lib.optionals (lib.getName blasProvider == "mkl") [
=======
  ++ lib.optionals (lib.getName blas.provider == "mkl") [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # The CMake install tries to add some hardcoded rpaths, incompatible
    # with the Nix store, which fails. Simply remove this step to get
    # rpaths that point to the Nix store.
    ./disable-cmake-mkl-rpath.patch
  ]
  ++ lib.optionals rocmSupport [
    # [ROCm] Make AOTriton bundling optional via BUILD_AOTRITON_INTO_WHEEL flag
    # https://github.com/pytorch/pytorch/pull/182030
    ./no-bundle-aotriton.patch
  ];

  postPatch =
    # Provide path to openssl binary for inductor code cache hash
    # InductorError: FileNotFoundError: [Errno 2] No such file or directory: 'openssl'
    ''
      substituteInPlace torch/_inductor/codecache.py \
        --replace-fail \
          '"openssl"' \
          '"${lib.getExe openssl}"'
    ''
    + ''
      substituteInPlace cmake/public/cuda.cmake \
        --replace-fail \
          'message(FATAL_ERROR "Found two conflicting CUDA' \
          'message(WARNING "Found two conflicting CUDA' \
        --replace-warn \
          "set(CUDAToolkit_ROOT" \
          "# Upstream: set(CUDAToolkit_ROOT"
      substituteInPlace third_party/gloo/cmake/Cuda.cmake \
        --replace-warn \
          "find_package(CUDAToolkit 7.0" \
          "find_package(CUDAToolkit"
    ''
    # annotations (3.7), print_function (3.0), with_statement (2.6) are all supported
    + ''
      sed -i -e "/from __future__ import/d" **.py
      substituteInPlace third_party/NNPACK/CMakeLists.txt \
        --replace-fail \
          "PYTHONPATH=" \
          'PYTHONPATH=$ENV{PYTHONPATH}:'
    ''
    # flag from cmakeFlags doesn't work, not clear why
    # setting it at the top of NNPACK's own CMakeLists does
    + ''
      sed -i '2s;^;set(PYTHON_SIX_SOURCE_DIR ${six.src})\n;' third_party/NNPACK/CMakeLists.txt
    ''
    # ATenConfig.cmake would otherwise point to the (temporary) scikit-build-core install prefix
    + ''
      substituteInPlace aten/src/ATen/CMakeLists.txt \
        --replace-fail \
          'set(ATEN_INCLUDE_DIR "''${CMAKE_INSTALL_PREFIX}/''${AT_INSTALL_INCLUDE_DIR}")' \
          'set(ATEN_INCLUDE_DIR "${placeholder "dev"}/include")'
    ''
    # Ensure that torch profiler unwind uses addr2line from nix
    + ''
      substituteInPlace torch/csrc/profiler/unwind/unwind.cpp \
        --replace-fail \
          'addr2line_binary_ = "addr2line"' \
          'addr2line_binary_ = "${lib.getExe' binutils "addr2line"}"'
    ''
    # Ensures torch compile can find and use compilers from nix.
    + ''
      substituteInPlace torch/_inductor/config.py \
        --replace-fail \
          '"clang++" if sys.platform == "darwin" else "g++"' \
          '"${cxx}"'
    ''
    # cpp_extension: find the compiler and ninja without relying on PATH.
    # Also add pybind11's headers, which upstream wheels vendor under torch/include.
    + ''
      substituteInPlace torch/utils/cpp_extension.py \
        --replace-fail \
          "compiler = os.environ.get('CXX', 'c++')" \
          "compiler = os.environ.get('CXX', '${cxx}')" \
        --replace-fail \
          "['ninja', '--version']" \
          "['${ninjaExe}', '--version']" \
        --replace-fail \
          "['ninja', '-v']" \
          "['${ninjaExe}', '-v']" \
        --replace-fail \
          "os.path.join(lib_include, 'torch', 'csrc', 'api', 'include')," \
          "os.path.join(lib_include, 'torch', 'csrc', 'api', 'include'), '${lib.getInclude pybind11}/include'," \
        --replace-fail \
          '"-I {}".format(sysconfig.get_path("include")),' \
          '"-I {}".format(sysconfig.get_path("include")), "-I ${lib.getInclude pybind11}/include",'
    ''
    # Doesn't pick up the environment variable?
    + lib.optionalString rocmSupport ''
      substituteInPlace third_party/kineto/libkineto/CMakeLists.txt \
        --replace-fail \
          "\''$ENV{ROCM_SOURCE_DIR}" \
          "${rocmtoolkit_joined}"

      patchShebangs aten/src/ATen/native/transformers/hip/flash_attn/ck/add_make_kernel_pt.sh
    ''
    # When possible, composable kernel as dependency, rather than built-in third-party
    + lib.optionalString (rocmSupport && !vendorComposableKernel) ''
      substituteInPlace aten/src/ATen/CMakeLists.txt \
        --replace-fail \
          "list(APPEND ATen_HIP_INCLUDE \''${CMAKE_CURRENT_SOURCE_DIR}/../../../third_party/composable_kernel/include)" \
          "" \
        --replace-fail \
          "list(APPEND ATen_HIP_INCLUDE \''${CMAKE_CURRENT_SOURCE_DIR}/../../../third_party/composable_kernel/library/include)" \
          ""
    ''
    # Remove PyTorch's FindCUDAToolkit.cmake and use CMake's default.
    # NOTE: Parts of pytorch rely on unmaintained FindCUDA.cmake with custom patches to support e.g.
    # newer architectures (sm_90a). We do want to delete vendored patches, but have to keep them
    # until https://github.com/pytorch/pytorch/issues/76082 is addressed
    + lib.optionalString cudaSupport ''
      rm cmake/Modules/FindCUDAToolkit.cmake
    ''
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # NVSHMEM 3.9 moved host/nvshmem{,x}_api.h to c_api/.
    # Use nvshmem_host.h instead, which exists since NVSHMEM 3.3.9.
    + lib.optionalString withNvshmem ''
      for f in torch/csrc/distributed/c10d/symm_mem/{NVSHMEMSymmetricMemory.cpp,nvshmem_team_manager.hpp}; do
        substituteInPlace "$f" \
          --replace-fail \
            "#include <host/nvshmem_api.h>" \
            "#include <nvshmem_host.h>" \
          --replace-fail \
            "#include <host/nvshmemx_api.h>" \
            ""
      done
    ''
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Otherwise, torch compile will fail at runtime if openmp is not available
    #   torch._inductor.exc.InductorError: CppCompileError: C++ compile error
    #   fatal error: 'omp.h' file not found
    + lib.optionalString stdenv.cc.isClang ''
      substituteInPlace torch/csrc/inductor/cpp_prefix.h \
        --replace-fail \
          "#include <omp.h>" \
          '#include "${lib.getInclude llvmPackages.openmp}/include/omp.h"'
    '';

  # NOTE(@connorbaker): Though we do not disable Gloo or MPI when building with CUDA support, caution should be taken
  # when using the different backends. Gloo's GPU support isn't great, and MPI and CUDA can't be used at the same time
  # without extreme care to ensure they don't lock each other out of shared resources.
  # For more, see https://github.com/open-mpi/ompi/issues/7733#issuecomment-629806195.
  preConfigure =
    lib.optionalString cudaSupport ''
      export TORCH_CUDA_ARCH_LIST="${gpuTargetString}"
      export CUDAToolkit_CUPTI_INCLUDE_DIR=${lib.getInclude cudaPackages.cuda_cupti}/include
      export CUDA_cupti_LIBRARY=${lib.getLib cudaPackages.cuda_cupti}/lib/libcupti.so
    ''
    + lib.optionalString (cudaSupport && cudaPackages ? cudnn) ''
      export CUDNN_INCLUDE_DIR=${lib.getLib cudnn}/include
      export CUDNN_LIB_DIR=${lib.getLib cudnn}/lib
    ''
    + lib.optionalString rocmSupport ''
      export ROCM_PATH=${rocmtoolkit_joined}
      export ROCM_SOURCE_DIR=${rocmtoolkit_joined}
      export PYTORCH_ROCM_ARCH="${gpuTargetString}"
      export CMAKE_CXX_FLAGS="-I${rocmtoolkit_joined}/include"
      python tools/amd_build/build_amd.py
    '';

  # Use pytorch's custom configurations
  dontUseCmakeConfigure = true;

  # causes possible redefinition of _FORTIFY_SOURCE
  hardeningDisable = [ "fortify3" ];

  env = {
    BUILD_NAMEDTENSOR = setBool true;
    BUILD_DOCS = setBool buildDocs;

    # We only do an imports check, so do not build tests either.
    BUILD_TEST = setBool false;

    # ninja hook doesn't automatically turn on ninja
    # because scikit-build-core is responsible for this
    CMAKE_GENERATOR = "Ninja";

    # Unlike MKL, oneDNN (née MKLDNN) is FOSS, so we enable support for
    # it by default. PyTorch currently uses its own vendored version
    # of oneDNN through Intel iDeep.
    USE_MKLDNN = setBool mklDnnSupport;
    USE_MKLDNN_CBLAS = setBool mklDnnSupport;

    # Avoid using pybind11 from git submodule
    # Also avoids pytorch exporting the headers of pybind11
    USE_SYSTEM_PYBIND11 = true;

    # Multicore CPU convnet support
    USE_NNPACK = 1;

    # Explicitly enable MPS for Darwin
    USE_MPS = setBool stdenv.hostPlatform.isDarwin;

    # building torch.distributed on Darwin is disabled by default
    # https://pytorch.org/docs/stable/distributed.html#torch.distributed.is_available
    USE_DISTRIBUTED = setBool true;

    # Override the (weirdly) wrong version set by default. See
    # https://github.com/NixOS/nixpkgs/pull/52437#issuecomment-449718038
    # https://github.com/pytorch/pytorch/blob/v1.0.0/setup.py#L267
    PYTORCH_BUILD_VERSION = finalAttrs.version;
    PYTORCH_BUILD_NUMBER = 0;

    # In-tree builds of NCCL are not supported.
    # Use NCCL when cudaSupport is enabled and nccl is available.
    USE_NCCL = setBool useSystemNccl;
    USE_SYSTEM_NCCL = finalAttrs.env.USE_NCCL;
    # Only read by FindNCCL.cmake (CUDA). ROCm finds RCCL through External/rccl.cmake.
    USE_STATIC_NCCL = setBool (useSystemNccl && cudaSupport && useStaticNccl);

    USE_NVSHMEM = setBool withNvshmem;

    # CMake defaults USE_MPI to ON and silently disables it when MPI isn't found; make the choice explicit.
    USE_MPI = setBool MPISupport;

    # Set the correct Python library path, broken since
    # https://github.com/pytorch/pytorch/commit/3d617333e
    PYTHON_LIB_REL_PATH = "${placeholder "out"}/${python.sitePackages}";

    # disable warnings as errors as they break the build on every compiler
    # bump, among other things.
    # Also of interest: pytorch ignores CXXFLAGS uses CFLAGS for both C and C++:
    # https://github.com/pytorch/pytorch/blob/v1.11.0/setup.py#L17
    NIX_CFLAGS_COMPILE = toString (
      [
        "-Wno-error"
      ]
      # fix build aarch64-linux build failure with GCC14
      ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
        "-Wno-error=incompatible-pointer-types"
      ]
    );
    USE_VULKAN = setBool vulkanSupport;
  }
  // lib.optionalAttrs cudaSupport {
    USE_CUSPARSELT = setBool withCusparselt;
    # torch's cuDSS backend doesn't build against cuDSS >= 0.8
    USE_CUDSS = setBool false;
    USE_CUFILE = setBool withCufile;
  }
  // lib.optionalAttrs vulkanSupport {
    VULKAN_SDK = shaderc.bin;
  }
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  // lib.optionalAttrs uccSupport {
    # cmake/External/ucc.cmake only supports a system UCC.
    USE_UCC = setBool true;
    USE_SYSTEM_UCC = setBool true;
  }
  // lib.optionalAttrs nvplSupport {
    # cmake/Dependencies.cmake links nvpl::blas_lp64_omp from find_package(NVPL_BLAS);
    # cmake/Modules/FindLAPACK.cmake then uses nvpl::lapack_lp64_omp from find_package(NVPL_LAPACK).
    BLAS = "NVPL";
  }
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  // lib.optionalAttrs rocmSupport {
    AOTRITON_INSTALLED_PREFIX = "${rocmPackages.aotriton}";
    # Don't copy AOTriton to output, load from AOTriton package
    BUILD_AOTRITON_INTO_WHEEL = false;
  };

  cmakeFlags = [
    (lib.cmakeFeature "PYTHON_SIX_SOURCE_DIR" "${six.src}")
    # (lib.cmakeBool "CMAKE_FIND_DEBUG_MODE" true)

    # The vendored fmt (>= 12) enables C++20 module scanning with clang, but the unwrapped
    # clang-scan-deps cannot find libc++ headers on darwin. torch only uses fmt-header-only.
    (lib.cmakeBool "FMT_MODULE" false)
    (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
  ]
  ++ lib.optionals cudaSupport [
    (lib.cmakeFeature "CUDAToolkit_VERSION" cudaPackages.cudaMajorMinorVersion)
    # Unbreaks version discovery in enable_language(CUDA) when wrapping nvcc with ccache
    # Cf. https://gitlab.kitware.com/cmake/cmake/-/issues/26363
    (lib.cmakeFeature "CMAKE_CUDA_COMPILER_TOOLKIT_VERSION" cudaPackages.cudaMajorMinorVersion)
  ];

  preBuild = ''
    export MAX_JOBS=$NIX_BUILD_CORES
    export TERM=dumb
  '';

  preFixup = ''
    function join_by { local IFS="$1"; shift; echo "$*"; }
    function strip2 {
      IFS=':'
      read -ra RP <<< $(patchelf --print-rpath $1)
      IFS=' '
      RP_NEW=$(join_by : ''${RP[@]:2})
      patchelf --set-rpath \$ORIGIN:''${RP_NEW} "$1"
    }
    for f in $(find ''${out} -name 'libcaffe2*.so')
    do
      strip2 $f
    done
  '';

  build-system = [
    cmake
    ninja
    numpy
    packaging
    pyyaml
    scikit-build-core
    six
    typing-extensions
  ];

  nativeBuildInputs = [
    which
    pybind11
    pkg-config
    removeReferencesTo
  ]
  ++ lib.optionals cudaSupport (
    with cudaPackages;
    [
      autoAddDriverRunpath
      cuda_nvcc
    ]
  )
  ++ lib.optionals isCudaJetson [ cudaPackages.autoAddCudaCompatRunpath ]
  # FindMPI locates MPI through its compiler wrappers (mpicc, mpicxx), which must be on PATH.
  ++ lib.optionals MPISupport [ mpi ]
  ++ lib.optionals rocmSupport [ rocmtoolkit_joined ];

  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
    blas
    blas.provider
=======
<<<<<<< HEAD
    blas
    blas.provider
=======
    (if nvplSupport then cudaPackages.nvpl_blas else blas)
    (if nvplSupport then cudaPackages.nvpl_lapack else blas.provider)
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    (if nvplSupport then cudaPackages.nvpl_blas else blas)
    (if nvplSupport then cudaPackages.nvpl_lapack else blas.provider)
=======
    blas
    blas.provider
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ]
  # Including openmp leads to two copies being used on ARM, which segfaults.
  # https://github.com/pytorch/pytorch/issues/149201#issuecomment-2776842320
  ++ lib.optionals (stdenv.cc.isClang && !stdenv.hostPlatform.isAarch64) [ llvmPackages.openmp ]
  ++ lib.optionals cudaSupport (
    with cudaPackages;
    [
      cccl # <thrust/*>
      cuda_cudart # cuda_runtime.h and libraries
      cuda_cupti # For kineto
      cuda_nvcc # crt/host_config.h; even though we include this in nativeBuildInputs, it's needed here too
      cuda_nvml_dev # <nvml.h>
      cuda_nvrtc
      nvtx # -llibNVToolsExt
      libcublas
      libcufft
      libcurand
      libcusolver
      libcusparse
    ]
    ++ lists.optionals (cudaPackages ? cudnn) [ cudnn ]
    ++ lists.optionals useSystemNccl [
      # Some platforms do not support NCCL (i.e., Jetson)
      (lib.getDev nccl) # Provides nccl.h
      (if useStaticNccl then lib.getOutput "static" nccl else lib.getLib nccl)
    ]
    ++ lists.optionals withNvshmem [
      cudaPackages.libnvshmem
    ]
    ++ lists.optionals withCufile [ cudaPackages.libcufile ]
    ++ lists.optionals withCusparselt [ cudaPackages.libcusparse_lt ]
    ++ [
      cuda_profiler_api # <cuda_profiler_api.h>
    ]
  )
  ++ lib.optionals rocmSupport [ rocmPackages.llvm.openmp ]
  ++ lib.optionals (cudaSupport || rocmSupport) [ effectiveMagma ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ numactl ]
  # MPS code uses MTLLanguageVersion3_2/4_0, only declared in the macOS 26 SDK
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ apple-sdk_26 ]
  ++ lib.optionals tritonSupport [ _tritonEffective ]
  ++ lib.optionals MPISupport [ mpi ]
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ++ lib.optionals uccSupport [
    ucc
    ucx
  ]
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ++ lib.optionals rocmSupport [
    rocmtoolkit_joined
    rocmPackages.clr # Added separately so setup hook applies
  ];

  dependencies = [
    filelock
    fsspec
    jinja2
    networkx
    setuptools
    sympy
    typing-extensions

    # torch/csrc requires `pybind11` at runtime
    pybind11
  ]
  ++ lib.optionals withTensorboard [
    pillow
    protobuf
    six
    tensorboard
  ]
  ++ lib.optionals tritonSupport [ _tritonEffective ]
  ++ lib.optionals vulkanSupport [
    vulkan-headers
    vulkan-loader
  ];

  propagatedCxxBuildInputs =
<<<<<<< HEAD
<<<<<<< HEAD
    [ ] ++ lib.optionals MPISupport [ mpi ] ++ lib.optionals rocmSupport [ rocmtoolkit_joined ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
    [ ] ++ lib.optionals MPISupport [ mpi ] ++ lib.optionals rocmSupport [ rocmtoolkit_joined ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    [ ]
    ++ lib.optionals MPISupport [ mpi ]
    ++ lib.optionals uccSupport [
      ucc
      ucx
    ]
    ++ lib.optionals rocmSupport [ rocmtoolkit_joined ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    [ ] ++ lib.optionals MPISupport [ mpi ] ++ lib.optionals rocmSupport [ rocmtoolkit_joined ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # Tests take a long time and may be flaky, so just sanity-check imports
  doCheck = false;

  pythonImportsCheck = [ "torch" ];

  nativeCheckInputs = [
    hypothesis
    ninja
    psutil
  ];

  checkPhase =
    with lib.versions;
    with lib.strings;
    concatStringsSep " " [
      "runHook preCheck"
      "${python.interpreter} test/run_test.py"
      "--exclude"
      (concatStringsSep " " [
        "utils" # utils requires git, which is not allowed in the check phase

        # "dataloader" # psutils correctly finds and triggers multiprocessing, but is too sandboxed to run -- resulting in numerous errors
        # ^^^^^^^^^^^^ NOTE: while test_dataloader does return errors, these are acceptable errors and do not interfere with the build

        # tensorboard has acceptable failures for pytorch 1.3.x due to dependencies on tensorboard-plugins
        (optionalString (majorMinor finalAttrs.version == "1.3") "tensorboard")
      ])
      "runHook postCheck"
    ];

  pythonRemoveDeps = [
    # In our dist-info the name is just "triton"
    "pytorch-triton-rocm"
  ];

  postInstall = ''
    find "$out/${python.sitePackages}/torch/include" "$out/${python.sitePackages}/torch/lib" -type f -exec remove-references-to -t ${stdenv.cc} '{}' +

    mkdir $dev

    # CppExtension requires that include files are packaged with the main
    # python library output; which is why they are copied here.
    cp -r $out/${python.sitePackages}/torch/include $dev/include

    # Cmake files under /share are different and can be safely moved. This
    # avoids unnecessary closure blow-up due to apple sdk references when
    # USE_DISTRIBUTED is enabled.
    mv $out/${python.sitePackages}/torch/share $dev/share

    # Fix up library paths for split outputs
    substituteInPlace \
      $dev/share/cmake/Torch/TorchConfig.cmake \
      --replace-fail \''${TORCH_INSTALL_PREFIX}/lib "$lib/lib"

    substituteInPlace \
      $dev/share/cmake/Caffe2/Caffe2Targets-release.cmake \
      --replace-fail \''${_IMPORT_PREFIX}/lib "$lib/lib"

    mkdir $lib
    mv $out/${python.sitePackages}/torch/lib $lib/lib
    ln -s $lib/lib $out/${python.sitePackages}/torch/lib
  ''
  + lib.optionalString rocmSupport ''
    substituteInPlace $dev/share/cmake/Tensorpipe/TensorpipeTargets-release.cmake \
      --replace-fail "\''${_IMPORT_PREFIX}/lib64" "$lib/lib"
  '';

  postFixup = ''
    mkdir -p "$cxxdev/nix-support"
    printWords "''${propagatedCxxBuildInputs[@]}" >> "$cxxdev/nix-support/propagated-build-inputs"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    for f in $(ls $lib/lib/*.dylib); do
        install_name_tool -id $lib/lib/$(basename $f) $f || true
    done

    install_name_tool -change @rpath/libshm.dylib $lib/lib/libshm.dylib $lib/lib/libtorch_python.dylib
    install_name_tool -change @rpath/libtorch.dylib $lib/lib/libtorch.dylib $lib/lib/libtorch_python.dylib
    install_name_tool -change @rpath/libc10.dylib $lib/lib/libc10.dylib $lib/lib/libtorch_python.dylib

    install_name_tool -change @rpath/libc10.dylib $lib/lib/libc10.dylib $lib/lib/libtorch.dylib

    install_name_tool -change @rpath/libtorch.dylib $lib/lib/libtorch.dylib $lib/lib/libshm.dylib
    install_name_tool -change @rpath/libc10.dylib $lib/lib/libc10.dylib $lib/lib/libshm.dylib
  '';

  # See https://github.com/NixOS/nixpkgs/issues/296179
  #
  # This is a quick hack to add `libnvrtc` to the runpath so that torch can find
  # it when it is needed at runtime.
  extraRunpaths =
    lib.optionals cudaSupport [ "${lib.getLib cudaPackages.cuda_nvrtc}/lib" ]
    # TensorPipe (torch.distributed.rpc) dlopens libibverbs.so.1 for its InfiniBand transport (TP_ENABLE_IBV) and, with
    # CUDA, its GPUDirect RDMA channel (TP_ENABLE_CUDA_GDR); both are built by default on Linux and are silently
    # unavailable when the library can't be found.
    ++ lib.optionals stdenv.hostPlatform.isLinux [ "${lib.getLib rdma-core}/lib" ];
  postPhases = lib.optionals stdenv.hostPlatform.isLinux [ "postPatchelfPhase" ];
  postPatchelfPhase = ''
    while IFS= read -r -d $'\0' elf ; do
      for extra in "''${extraRunpaths[@]}" ; do
        echo patchelf "$elf" --add-rpath "$extra" >&2
        patchelf "$elf" --add-rpath "$extra"
      done
    done < <(
      find "''${!outputLib}" "$out" -type f -iname '*.so' -print0
    )
  '';

  # Builds in 2+h with 2 cores, and ~15m with a big-parallel builder.
  requiredSystemFeatures = [ "big-parallel" ];

  passthru = {
    inherit
      cudaSupport
      cudaPackages
      rocmSupport
      rocmPackages
      unroll-src
      gpuTargetString
      rocmtoolkit_joined
      withCusparselt
      withCufile
      ;
    cudaCapabilities = if cudaSupport then supportedCudaCapabilities else [ ];
    # At least for 1.10.2 `torch.fft` is unavailable unless BLAS provider is MKL. This attribute allows for easy detection of its availability.
<<<<<<< HEAD
<<<<<<< HEAD
    blasProvider = blas.provider;
=======
<<<<<<< HEAD
    blasProvider = blas.provider;
=======
    inherit blasProvider;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    inherit blasProvider;
=======
    blasProvider = blas.provider;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    triton = _tritonEffective;
    # To help debug when a package is broken due to CUDA support
    inherit brokenConditions;
    tests = callPackage ../tests {
      inherit rocmSupport cudaSupport;
    };
  };

  meta = {
    changelog = "https://github.com/pytorch/pytorch/releases/tag/v${finalAttrs.version}";
    # keep PyTorch in the description so the package can be found under that name on search.nixos.org
    description = "PyTorch: Tensors and Dynamic neural networks in Python with strong GPU acceleration";
    homepage = "https://pytorch.org/";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      caniko
      GaetanLepage
      LunNova # esp. for ROCm
      teh
      thoughtpolice
      tscholak
    ]; # tscholak esp. for darwin-related builds
    platforms =
      lib.platforms.linux ++ lib.optionals (!cudaSupport && !rocmSupport) lib.platforms.darwin;
    broken = builtins.any trivial.id (builtins.attrValues brokenConditions);
  };
})
