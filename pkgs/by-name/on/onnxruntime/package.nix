{
  lib,
  config,
  stdenv,
  fetchFromGitHub,
  applyPatches,
  abseil-cpp,
  buildPackages,
  cmake,
  eigen_5,
  flatbuffers_23,
  glibcLocales,
  gtest,
  howard-hinnant-date,
  libpng,
  nlohmann_json,
  pkg-config,
  python3Packages,
  removeReferencesTo,
  re2,
  zlib,
  protobuf,
  microsoft-gsl,
  darwinMinVersionHook,
  pythonSupport ? (stdenv.buildPlatform.canExecute stdenv.hostPlatform),
  cudaSupport ? config.cudaSupport,
  ncclSupport ? cudaSupport && cudaPackages.nccl.meta.available,
  tensorrtSupport ? cudaSupport && cudaPackages.tensorrt.meta.available,
  openvinoSupport ? stdenv.hostPlatform.isLinux,
  rocmSupport ? config.rocmSupport,
  coremlSupport ? stdenv.hostPlatform.isDarwin,
  withFullProtobuf ? false,
  cudaPackages ? { },
  openvino,
  rocmPackages,
}@inputs:

let
  stdenv = throw "Use effectiveStdenv instead";
  effectiveStdenv = if cudaSupport then cudaPackages.backendStdenv else inputs.stdenv;
  inherit (cudaPackages) cuda_nvcc;

  cudaArchitecturesString = cudaPackages.flags.cmakeCudaArchitecturesString;

  # TODO: update the following dependencies according to:
  # https://github.com/microsoft/onnxruntime/blob/v<VERSION>/cmake/deps.txt

  mp11-src = fetchFromGitHub {
    name = "mp11-src";
    owner = "boostorg";
    repo = "mp11";
    tag = "boost-1.82.0";
    hash = "sha256-cLPvjkf2Au+B19PJNrUkTW/VPxybi1MpPxnIl4oo4/o=";
  };

  cpuinfo-src = fetchFromGitHub {
    name = "cpuinfo-src";
    owner = "pytorch";
    repo = "cpuinfo";
    rev = "66ee79c038d70dad9f08705b2c9b3e58f6d8f512";
    hash = "sha256-A+kTj3GthwmO2kKeG3gG/zjvvt45OmuEvAtRLzwfEyM=";
  };

  safeint-src = fetchFromGitHub {
    name = "safeint-src";
    owner = "dcleblanc";
    repo = "safeint";
    tag = "3.0.28";
    hash = "sha256-pjwjrqq6dfiVsXIhbBtbolhiysiFlFTnx5XcX77f+C0=";
  };

  onnx-src = fetchFromGitHub {
    name = "onnx-src";
    owner = "onnx";
    repo = "onnx";
    tag = "v1.23.2";
    hash = "sha256-5o8WhE8nQbDWN2gDs+HF1wrXbMqYg5/h0FrF5y1cils=";
  };

  cutlass-src = fetchFromGitHub {
    name = "cutlass-src";
    owner = "NVIDIA";
    repo = "cutlass";
    tag = "v4.7.0";
    hash = "sha256-y8xejQ57FQH2NuyRdzrOQy11p3r40v8hrGoRTp265zU=";
  };

  deep_gemm-src = fetchFromGitHub {
    name = "deep_gemm-src";
    owner = "deepseek-ai";
    repo = "DeepGEMM";
    rev = "559d79fb6994a58b8a15b4b93bf13ccc16edf247";
    hash = "sha256-g7mFyGrNqjS8I52Yu4c6Jf9SAUAToI9D7VbmfGMulEo=";
  };

  dlpack-src = fetchFromGitHub {
    name = "dlpack-src";
    owner = "dmlc";
    repo = "dlpack";
    rev = "84d107bf416c6bab9ae68ad285876600d230490d";
    hash = "sha256-kIHBgTYaHEmweRBFtRl1pXhOyQ5TEwU8dLUssTMEnpc=";
  };

  coremltools-src = fetchFromGitHub {
    name = "coremltools-src";
    owner = "apple";
    repo = "coremltools";
    tag = "9.0";
    hash = "sha256-A2hwsJtLM2lSTVVZW+qI5ppMNMF9SKlWZs/1wC9YAxs=";
  };

  fp16-src = fetchFromGitHub {
    name = "fp16-src";
    owner = "Maratyszcza";
    repo = "FP16";
    rev = "0a92994d729ff76a58f692d3028ca1b64b145d91";
    hash = "sha256-m2d9bqZoGWzuUPGkd29MsrdscnJRtuIkLIMp3fMmtRY=";
  };

  psimd-src = fetchFromGitHub {
    name = "psimd-src";
    owner = "Maratyszcza";
    repo = "psimd";
    rev = "072586a71b55b7f8c584153d223e95687148a900";
    hash = "sha256-lV+VZi2b4SQlRYrhKx9Dxc6HlDEFz3newvcBjTekupo=";
  };

  isCudaJetson = cudaSupport && cudaPackages.flags.isJetsonBuild;

  disabledTests =
    lib.optionals effectiveStdenv.hostPlatform.isMusl [
      "ContribOpTest.StringNormalizer*"
    ]
    ++ lib.optionals openvinoSupport [
      # OpenVINO 2026.5 CPU plugin miscomputes uint32 Divide for divisors >= 2^31
      # https://github.com/openvinotoolkit/openvino/issues/41343
      "BitShiftOpTest.RightShiftByBitWidth_Uint32"
    ];
in
effectiveStdenv.mkDerivation (finalAttrs: {
  pname = "onnxruntime";
  version = "1.32.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "onnxruntime";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-eZpyDFBVyJapuXTkz0AwHzv3fNj6a7MpYviPIdPINxw=";
  };

  patches = [
    # Add missing include which is only needed on musl (is implied in other includes on glibc)
    # https://github.com/microsoft/onnxruntime/pull/26969
    ./musl-cstdint.patch

    # Fix build of unit tests with musl libc
    # https://github.com/microsoft/onnxruntime/issues/9155
    # Patch adapted from https://gitlab.alpinelinux.org/alpine/aports/-/raw/462dfe0eb4b66948fe48de44545cc22bb64fdf9f/community/onnxruntime/0001-Remove-MATH_NO_EXCEPT-macro.patch
    ./remove-MATH_NO_EXCEPT-macro.patch

    # https://github.com/microsoft/onnxruntime/pull/33302
    ./accept-microsoft-gsl-5.patch
  ]
  ++ lib.optionals openvinoSupport [
    # Allocate an empty ov::Tensor when ORT binds nullptr for zero-element inputs
    # https://github.com/microsoft/onnxruntime/issues/34725
    ./openvino-ep-bind-empty-inputs.patch
  ]
  ++ lib.optionals cudaSupport [
    # Drop the orphaned ShardedMoE CUDA contrib op, whose ft_moe backend was removed upstream
    # Drop once upstream ports the op instead: https://github.com/microsoft/onnxruntime/pull/31191
    ./drop-orphaned-sharded-moe.patch

    # Add missing <cstdint> include (`uint32_t` is undefined with nvcc)
    ./dynamic-sparse-attention-cstdint.patch
  ];

  postPatch = ''
    substituteInPlace cmake/libonnxruntime.pc.cmake.in \
      --replace-fail \
        '$'{prefix}/@CMAKE_INSTALL_ \
        @CMAKE_INSTALL_

    echo "find_package(cudnn_frontend REQUIRED)" > cmake/external/cudnn_frontend.cmake

    substituteInPlace onnxruntime/core/platform/posix/env.cc \
      --replace-fail \
        "return PathString{};" \
        "return PathString(\"$out/lib/\");"
  ''
  # Fix FP4 compilation for sm_107 (Rubin):
  # https://github.com/microsoft/onnxruntime/pull/34919
  + lib.optionalString cudaSupport ''
    substituteInPlace cmake/external/cuda_configuration.cmake \
      --replace-fail \
        'set(ARCHITECTURES_WITH_ACCEL "90" "100" "103" "110" "120" "121")' \
        'set(ARCHITECTURES_WITH_ACCEL "90" "100" "103" "107" "110" "120" "121")'
  ''
  + lib.optionalString effectiveStdenv.hostPlatform.isDarwin ''
    substituteInPlace cmake/onnxruntime.cmake \
      --replace-fail \
        "INSTALL_NAME_DIR @rpath" \
        "INSTALL_NAME_DIR $out/lib"
  ''
  + lib.optionalString rocmSupport ''
    patchShebangs tools/ci_build/hipify-perl
  ''
  # https://github.com/NixOS/nixpkgs/pull/226734#issuecomment-1663028691
  + lib.optionalString (effectiveStdenv.hostPlatform.system == "aarch64-linux") ''
    rm -v onnxruntime/test/optimizer/nhwc_transformer_test.cc
  '';

  postBuild = lib.optionalString pythonSupport ''
    ${python3Packages.python.interpreter} ../setup.py bdist_wheel
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    python3Packages.python
  ]
  ++ lib.optionals pythonSupport (
    with python3Packages;
    [
      pip
      python
      pythonOutputDistHook
      setuptools
      wheel
    ]
  )
  ++ lib.optionals cudaSupport [
    cudaPackages.cuda_nvcc
    removeReferencesTo
  ]
  ++ lib.optionals isCudaJetson [
    cudaPackages.autoAddCudaCompatRunpath
  ];

  buildInputs = [
    # Since 1.32.0, upstream pins Eigen 5.0.1 and backports a fix for int64 comparisons on SSE2
    # (wrong Clip/Sign results): https://gitlab.com/libeigen/eigen/-/merge_requests/2831
    (eigen_5.overrideAttrs (old: {
      patches = old.patches or [ ] ++ [
        "${finalAttrs.src}/cmake/patches/eigen/sse2-pcmp-lt-int64-sign.patch"
      ];
    }))
    glibcLocales
    howard-hinnant-date
    libpng
    nlohmann_json
    microsoft-gsl
    protobuf
    zlib
  ]
  ++ lib.optionals pythonSupport (
    with python3Packages;
    [
      numpy
      pybind11
      packaging
    ]
  )
  ++ lib.optionals cudaSupport (
    with cudaPackages;
    [
      cccl # cub/cub.cuh
      libcublas # cublas_v2.h
      libcurand # curand.h
      libcusparse # cusparse.h
      libcufft # cufft.h
      cudnn # cudnn.h
      cudnn-frontend
      cuda_cudart
      nvtx # nvtx3/nvToolsExt.h
    ]
    ++ lib.optionals ncclSupport [ nccl ]
    ++ lib.optionals tensorrtSupport [ tensorrt ]
  )
  ++ lib.optionals rocmSupport [
    rocmPackages.clr
    rocmPackages.hipblas
    rocmPackages.hipblaslt
    rocmPackages.hipcub
    rocmPackages.hipfft
    rocmPackages.hiprand
    rocmPackages.hipsparse
    rocmPackages.rocblas
    rocmPackages.rocprim
    rocmPackages.rocrand
    rocmPackages.rocthrust
    rocmPackages.miopen
    rocmPackages.migraphx
    rocmPackages.rccl
    rocmPackages.rocm-smi
    rocmPackages.roctracer
  ]
  ++ lib.optionals openvinoSupport [
    openvino
  ]
  ++ lib.optionals effectiveStdenv.hostPlatform.isDarwin [
    (darwinMinVersionHook "13.3")
  ];

  nativeCheckInputs = lib.optionals pythonSupport (
    with python3Packages;
    [
      onnx
      pytest
      sympy
    ]
  );

  checkInputs = [
    gtest
  ];

  # TODO: build server, and move .so's to lib output
  # Python's wheel is stored in a separate dist output
  outputs = [
    "out"
    "dev"
  ]
  ++ lib.optionals pythonSupport [ "dist" ];

  separateDebugInfo = true;

  enableParallelBuilding = true;

  cmakeDir = "../cmake";

  cmakeFlags = [
    # Library updates and similar often cause build failures with -Werror.
    # There is utility in this for upstream, but for Nixpkgs it mostly causes
    # churn to work around, so we make warnings non-fatal.
    "--compile-no-warning-as-error"
    (lib.cmakeBool "ABSL_ENABLE_INSTALL" true)
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
    (lib.cmakeBool "FETCHCONTENT_QUIET" false)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_ABSEIL_CPP" abseil-cpp.src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_DLPACK" dlpack-src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_FLATBUFFERS" flatbuffers_23.src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_MP11" mp11-src.outPath)
    # Since 1.31.0, upstream patches onnx (e.g. LayerNormalization axis validation)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_ONNX"
      (applyPatches {
        name = "onnx-src-patched";
        src = onnx-src;
        patches = [ "${finalAttrs.src}/cmake/patches/onnx/onnx.patch" ];
        patchFlags = [
          "-p1"
          "--ignore-whitespace"
        ];
      }).outPath
    )
    # Since 1.31.0, upstream no longer looks for a system cpuinfo and relies on its own patches
    # (e.g. thread-safe deinitialization, https://github.com/pytorch/cpuinfo/pull/400)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_PYTORCH_CPUINFO"
      (applyPatches {
        name = "cpuinfo-src-patched";
        src = cpuinfo-src;
        patches =
          lib.optionals effectiveStdenv.hostPlatform.isLinux [
            "${finalAttrs.src}/cmake/patches/cpuinfo/fix_missing_sysfs_fallback.patch"
          ]
          ++ [
            "${finalAttrs.src}/cmake/patches/cpuinfo/enable_deinit_refcounting.patch"
          ];
      }).outPath
    )
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_RE2" re2.src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_SAFEINT" safeint-src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_TRY_FIND_PACKAGE_MODE" "ALWAYS")
    # fails to find protoc on darwin, so specify it
    (lib.cmakeFeature "ONNX_CUSTOM_PROTOC_EXECUTABLE" (lib.getExe buildPackages.protobuf))
    (lib.cmakeBool "onnxruntime_BUILD_SHARED_LIB" true)
    (lib.cmakeBool "onnxruntime_BUILD_UNIT_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "onnxruntime_USE_FULL_PROTOBUF" withFullProtobuf)
    (lib.cmakeBool "onnxruntime_USE_CUDA" cudaSupport)
    (lib.cmakeBool "onnxruntime_USE_NCCL" ncclSupport)
    (lib.cmakeBool "onnxruntime_USE_MIGRAPHX" rocmSupport)
    (lib.cmakeBool "onnxruntime_USE_COREML" coremlSupport)
    # With GCC 16, LTO miscompiles (wrong devirtualization in IPA-CP clones), segfaulting unit tests
    (lib.cmakeBool "onnxruntime_ENABLE_LTO" false)
    (lib.cmakeBool "onnxruntime_USE_TELEMETRY" false)
    # GCC 16 implemented P0952R2, which changes the output of libstdc++'s
    # std::generate_canonical. Some of onnxruntime('s tests) rely on this old
    # behavior, so we restore the old behavior with the provided macro. Based
    # on a fix suggested by upstream at
    # https://github.com/microsoft/onnxruntime/pull/31346#issuecomment-5688923246
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-D_GLIBCXX_USE_OLD_GENERATE_CANONICAL")
  ]
  ++ lib.optionals openvinoSupport [
    (lib.cmakeBool "onnxruntime_USE_OPENVINO" true)
    (lib.cmakeFeature "onnxruntime_USE_OPENVINO_AUTO" (
      if effectiveStdenv.hostPlatform.system == "x86_64-linux" then "NPU,GPU,CPU" else "GPU"
    ))
    (lib.cmakeBool "onnxruntime_USE_OPENVINO_GPU" true)
    (lib.cmakeBool "onnxruntime_USE_OPENVINO_CPU" (
      effectiveStdenv.hostPlatform.system == "x86_64-linux"
    ))
    (lib.cmakeBool "onnxruntime_USE_OPENVINO_NPU" (
      effectiveStdenv.hostPlatform.system == "x86_64-linux"
    ))
    (lib.cmakeFeature "OpenVINO_DIR" "${lib.getDev openvino}/runtime/cmake")
    # RTTI is disabled in default non-python builds (https://onnxruntime.ai/docs/build/custom.html#basic),
    # but disabling it with OpenVINO will fail with `error: cannot use 'typeid' with '-fno-rtti'`
    (lib.cmakeBool "onnxruntime_DISABLE_RTTI" false)
  ]
  ++ lib.optionals pythonSupport [
    (lib.cmakeBool "onnxruntime_ENABLE_PYTHON" true)
  ]
  ++ lib.optionals cudaSupport [
    # Skip check_language's nested CMake probe, which does not inherit Nix's CUDA flags.
    # ONNX Runtime's enable_language call still checks the explicit toolchain.
    (lib.cmakeFeature "CMAKE_CUDA_COMPILER" (lib.getExe cuda_nvcc))

    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_CUTLASS" cutlass-src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_DEEP_GEMM" deep_gemm-src.outPath)
    (lib.cmakeFeature "onnxruntime_CUDNN_HOME" cudaPackages.cudnn.outPath)
    (lib.cmakeFeature "CMAKE_CUDA_ARCHITECTURES" cudaArchitecturesString)
    (lib.cmakeFeature "onnxruntime_NVCC_THREADS" "1")
  ]
  ++ lib.optionals tensorrtSupport [
    (lib.cmakeBool "onnxruntime_USE_TENSORRT" true)
    (lib.cmakeBool "onnxruntime_USE_TENSORRT_BUILTIN_PARSER" true)
    (lib.cmakeFeature "onnxruntime_TENSORRT_HOME" "") # Only used as a find hint
  ]
  ++ lib.optionals rocmSupport [
    (lib.cmakeFeature "CMAKE_HIP_ARCHITECTURES" (
      builtins.concatStringsSep ";" rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets
    ))
    (lib.cmakeFeature "onnxruntime_ROCM_HOME" rocmPackages.clr.outPath)
    # Incompatible with packaged version, far too slow to build vendored version
    (lib.cmakeBool "onnxruntime_USE_COMPOSABLE_KERNEL" false)
    (lib.cmakeBool "onnxruntime_USE_COMPOSABLE_KERNEL_CK_TILE" false)
  ]
  ++ lib.optionals coremlSupport [
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_COREMLTOOLS" coremltools-src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_FP16" fp16-src.outPath)
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_PSIMD" psimd-src.outPath)
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5") # needed for psimd
  ];

  env =
    lib.optionalAttrs effectiveStdenv.hostPlatform.isLinux {
      NIX_LDFLAGS = "-z,noexecstack";
    }
    // lib.optionalAttrs rocmSupport {
      MIOPEN_PATH = rocmPackages.miopen;
      # HIP steps fail to find ROCm libs when not in HIPFLAGS, causing
      # fatal error: 'rocrand/rocrand.h' file not found
      HIPFLAGS = lib.concatMapStringsSep " " (pkg: "-I${lib.getInclude pkg}/include") [
        rocmPackages.hipblas
        rocmPackages.hipcub
        rocmPackages.hiprand
        rocmPackages.hipsparse
        rocmPackages.rocblas
        rocmPackages.rocprim
        rocmPackages.rocrand
        rocmPackages.rocthrust
      ];
    }
    // lib.optionalAttrs effectiveStdenv.hostPlatform.isMusl {
      NIX_CFLAGS_COMPILE = "-DFLATBUFFERS_LOCALE_INDEPENDENT=0";
    }
    // lib.optionalAttrs (disabledTests != [ ]) {
      GTEST_FILTER = "*:-${lib.concatStringsSep ":" disabledTests}";
    };

  doCheck =
    !(
      cudaSupport
      || rocmSupport
      || coremlSupport
      # cross-compiled test binaries can't execute on the build platform
      || (effectiveStdenv.hostPlatform != effectiveStdenv.buildPlatform)
      || builtins.elem effectiveStdenv.buildPlatform.system [
        # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox
        "aarch64-linux"
        # 1 - onnxruntime_test_all (Failed)
        # 4761 tests from 311 test suites ran, 57 failed.
        "loongarch64-linux"
      ]
    );

  requiredSystemFeatures = lib.optionals (cudaSupport || rocmSupport) [ "big-parallel" ];

  hardeningEnable = lib.optionals (effectiveStdenv.hostPlatform.system == "loongarch64-linux") [
    "nostrictaliasing"
  ];
  hardeningDisable = lib.optional effectiveStdenv.hostPlatform.isMusl "fortify";

  # perform parts of `tools/ci_build/github/linux/copy_strip_binary.sh`
  postInstall = ''
    install -m644 -Dt $out/include \
      ../include/onnxruntime/core/framework/provider_options.h \
      ../include/onnxruntime/core/providers/cpu/cpu_provider_factory.h \
      ../include/onnxruntime/core/session/onnxruntime_*.h \
      ../include/onnxruntime/core/providers/coreml/coreml_provider_factory.h
  '';

  # See comments in `cudaPackages.nccl`
  postFixup = lib.optionalString cudaSupport (
    ''
      remove-references-to -t "${lib.getBin cuda_nvcc}" ''${!outputLib}/lib/libonnxruntime_providers_cuda.so
    ''
    # cuDNN and cuFFT are dlopen'ed since 1.31.0
    + ''
      patchelf --add-rpath "${
        lib.makeLibraryPath [
          cudaPackages.cudnn
          cudaPackages.libcufft
        ]
      }" ''${!outputLib}/lib/libonnxruntime_providers_cuda.so
    ''
  );

  disallowedRequisites = lib.optionals cudaSupport [
    # nvlink records its library directories in the device code; cuda_nvcc's nvlink wrapper removes them.
    (lib.getBin cuda_nvcc)
  ];

  passthru = {
    inherit cudaSupport cudaPackages ncclSupport; # for the python module
    inherit protobuf;
    tests = lib.optionalAttrs pythonSupport {
      python = python3Packages.onnxruntime;
    };
  };

  meta = {
    description = "Cross-platform, high performance scoring engine for ML models";
    longDescription = ''
      ONNX Runtime is a performance-focused complete scoring engine
      for Open Neural Network Exchange (ONNX) models, with an open
      extensible architecture to continually address the latest developments
      in AI and Deep Learning. ONNX Runtime stays up to date with the ONNX
      standard with complete implementation of all ONNX operators, and
      supports all ONNX releases (1.2+) with both future and backwards
      compatibility.
    '';
    homepage = "https://github.com/microsoft/onnxruntime";
    changelog = "https://github.com/microsoft/onnxruntime/releases/tag/${finalAttrs.src.tag}";
    # https://github.com/microsoft/onnxruntime/blob/master/BUILD.md#architectures
    platforms = lib.platforms.unix;
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      puffnfresh
      ck3d
    ];
    #  [libprotobuf ERROR /build/source/src/google/protobuf/descriptor_database.cc:642] File already
    # exists in database: onnx/onnx-ml.proto
    # https://github.com/onnx/onnx/issues/6094
    broken = withFullProtobuf;
  };
})
