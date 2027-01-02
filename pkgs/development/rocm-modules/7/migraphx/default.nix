{
  lib,
  stdenv,
  callPackage,
  runCommand,
  fetchFromGitHub,
  rocmUpdateScript,
  pkg-config,
  cmake,
  rocm-cmake,
  clr,
  openmp,
  rocblas,
  hipblas-common,
  hipblas,
  hipblaslt,
  rocmlir,
  miopen,
  protobuf,
  abseil-cpp,
  half,
  nlohmann_json,
  boost,
  msgpack-cxx,
  sqlite,
  # TODO(@LunNova): Swap to `onednn` once v3 is supported
  # Upstream issue: https://github.com/ROCm/AMDMIGraphX/issues/4351
  onednn_2,
  blaze,
  texliveSmall,
  doxygen,
  sphinx,
  docutils,
  ghostscript,
  python3Packages,
  opencv4,
  writableTmpDirAsHomeHook,
  buildDocs ? false,
  buildTests ? false,
  gpuTargets ? clr.localGpuTargets or clr.gpuTargets,
}:

let
  # this standard version needs to match the version that migraphx pins, or
  # compilation fails if the pinned version is not the same as the compiler's
  # default.
  # https://github.com/ROCm/AMDMIGraphX/blob/07ef4ba4f9ef95d241b7be165e60ad148f3344ee/CMakeLists.txt#L143-L148
  abseil-cpp' = abseil-cpp.override { cxxStandard = "17"; };

  latex = lib.optionalAttrs buildDocs (
    texliveSmall.withPackages (
      ps: with ps; [
        latexmk
        tex-gyre
        fncychap
        wrapfig
        capt-of
        framed
        needspace
        tabulary
        varwidth
        titlesec
        epstopdf
      ]
    )
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "migraphx";
  version = "7.2.4";

  outputs = [
    "out"
  ]
  ++ lib.optionals buildDocs [
    "doc"
  ]
  ++ lib.optionals buildTests [
    "test"
  ];

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "AMDMIGraphX";
    tag = "rocm-${finalAttrs.version}";
    hash = "sha256-oDVJn2vwSoLxrA5ynRduZ3uRR8XhBa0pAf3Vyx7o3HE=";
  };

  nativeBuildInputs = [
    pkg-config
    cmake
    rocm-cmake
    clr
    python3Packages.python
  ]
  ++ lib.optionals buildDocs [
    latex
    doxygen
    sphinx
    docutils
    ghostscript
    python3Packages.sphinx-rtd-theme
    python3Packages.breathe
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    openmp
    rocblas
    hipblas-common
    hipblas
    hipblaslt
    rocmlir
    miopen
    protobuf
    half
    nlohmann_json
    boost
    msgpack-cxx
    sqlite
    onednn_2
    blaze
    python3Packages.pybind11
    python3Packages.onnx
  ];

  env.LDFLAGS = "-Wl,--allow-shlib-undefined";

  cmakeFlags = [
    "-DMIGRAPHX_ENABLE_GPU=ON"
    "-DMIGRAPHX_ENABLE_CPU=ON"
    "-DMIGRAPHX_ENABLE_FPGA=ON"
    "-DMIGRAPHX_ENABLE_MLIR=ON"
    "-DCMAKE_C_COMPILER=amdclang"
    "-DCMAKE_CXX_COMPILER=amdclang++"
    "-DCMAKE_VERBOSE_MAKEFILE=ON"
    "-DEMBED_USE=CArrays" # Fixes error with lld
    "-DDMIGRAPHX_ENABLE_PYTHON=ON"
    "-DROCM_PATH=${clr}"
    "-DHIP_ROOT_DIR=${clr}"
    # migraphx relies on an incompatible fork of composable_kernel
    # migraphxs relies on miopen which relies on current composable_kernel
    # impossible to build with this ON; we can't link both of them even if we package both
    "-DMIGRAPHX_USE_COMPOSABLEKERNEL=OFF"
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
    "-DGPU_TARGETS=${lib.concatStringsSep ";" gpuTargets}"
  ];

  postPatch = ''
    export CXXFLAGS+=" -w -isystem${rocmlir}/include/rocmlir -I${half}/include -I${lib.getInclude abseil-cpp'}/include -I${hipblas-common}/include -I${lib.getInclude protobuf}/include"
    patchShebangs tools

    # `error: '__clang_hip_runtime_wrapper.h' file not found [clang-diagnostic-error]`
    substituteInPlace CMakeLists.txt \
      --replace "set(MIGRAPHX_TIDY_ERRORS ALL)" ""

    # Fix Unicode minus sign (U+2212) in comment that breaks EMBED_USE=CArrays
    # The embed mechanism generates char[] arrays that can't store unicode −
    # which has values >127
    substituteInPlace src/targets/gpu/kernels/include/migraphx/kernels/bit.hpp \
      --replace-fail "// popcount(~(x | −x))" "// popcount(~(x | -x))"

    # Namespace TensorFlow .proto filenames and package so libmigraphx_tf.so does
    # not collide with libopencv_dnn.so (duplicate tensor_shape.proto, etc.) or
    # libtensorflow_framework.so (duplicate tensorflow.TensorShapeProto) in the
    # shared libprotobuf DescriptorPool::GeneratedDatabase().
    # https://github.com/ROCm/AMDMIGraphX/issues/5089
    for proto in src/tf/*.proto; do
      base=$(basename "$proto")
      mv "$proto" "src/tf/migraphx_tf_$base"
    done
    sed -i -E 's/^([[:space:]]+)([a-z_]+\.proto)$/\1migraphx_tf_\2/' src/tf/CMakeLists.txt
    grep -Fq "migraphx_tf_tensor_shape.proto" src/tf/CMakeLists.txt
    for proto in src/tf/migraphx_tf_*.proto; do
      substituteInPlace "$proto" \
        --replace-fail "package tensorflow;" "package tensorflow_for_migraphx;"
      sed -i -E 's|^import "([^"]+\.proto)";|import "migraphx_tf_\1";|' "$proto"
    done
    substituteInPlace src/tf/include/migraphx/tf/tf_parser.hpp \
      --replace-fail "#include <graph.pb.h>" "#include <migraphx_tf_graph.pb.h>" \
      --replace-fail "// namespace tf = tf_for_migraphx;" "namespace tensorflow = tensorflow_for_migraphx;"
    substituteInPlace src/tf/tf_parser.cpp \
      --replace-fail "#include <graph.pb.h>" "#include <migraphx_tf_graph.pb.h>"
  ''
  + lib.optionalString (!buildDocs) ''
    substituteInPlace CMakeLists.txt \
      --replace "add_subdirectory(doc)" ""
  ''
  + lib.optionalString (!buildTests) ''
    substituteInPlace CMakeLists.txt \
      --replace "add_subdirectory(test)" ""
  '';

  # Unfortunately, it seems like we have to call make on this manually
  preInstall = lib.optionalString buildDocs ''
    make -j$NIX_BUILD_CORES doc
    cd ../doc/pdf
    make -j$NIX_BUILD_CORES
    cd -
  '';

  postInstall =
    lib.optionalString buildDocs ''
      mv ../doc/html $out/share/doc/migraphx
      mv ../doc/pdf/MIGraphX.pdf $out/share/doc/migraphx
    ''
    + lib.optionalString buildTests ''
      mkdir -p $test/bin
      mv bin/test_* $test/bin
      patchelf $test/bin/test_* --shrink-rpath --allowed-rpath-prefixes "$NIX_STORE"
    '';

  passthru.impureTests = {
    # NIXPKGS_ALLOW_UNFREE=1 bash $(nix-build -A rocmPackages.migraphx.impureTests.migraphx-driver)
    migraphx-driver = callPackage ./test-migraphx-driver.nix {
      migraphx = finalAttrs.finalPackage;
    };
  };
  passthru.tests.opencv-dnn-coexistence = runCommand "migraphx-opencv-dnn-coexistence" { } ''
    ${python3Packages.python.interpreter} -c '
    import ctypes
    ctypes.CDLL("${opencv4}/lib/libopencv_dnn.so", mode=ctypes.RTLD_GLOBAL)
    ctypes.CDLL("${finalAttrs.finalPackage}/lib/libmigraphx_c.so.3")
    '
    touch "$out"
  '';
  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };

  meta = {
    description = "AMD's graph optimization engine";
    homepage = "https://github.com/ROCm/AMDMIGraphX";
    license = lib.licenses.mit;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
