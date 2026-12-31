{
  lib,
  stdenv,
  cmake,
  ninja,
  torch-mlir,
  llvm,
  python,
  nanobind,
}:

stdenv.mkDerivation {
  pname = torch-mlir.pname + "-llvm";
  inherit (torch-mlir) version src;

  requiredSystemFeatures = [ "big-parallel" ];

  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    python
    nanobind
  ];

  cmakeDir = "../externals/llvm-project/llvm";

  cmakeFlags = [
    (lib.cmakeFeature "LLVM_ENABLE_PROJECTS" "mlir")
    (lib.cmakeFeature "LLVM_TARGETS_TO_BUILD" "host")
    (lib.cmakeBool "LLVM_ENABLE_ASSERTIONS" true)
    (lib.cmakeBool "LLVM_BUILD_TOOLS" false)
    (lib.cmakeBool "LLVM_INSTALL_UTILS" true)
    (lib.cmakeBool "LLVM_INCLUDE_TESTS" false)
    (lib.cmakeBool "LLVM_INCLUDE_BENCHMARKS" false)
    (lib.cmakeBool "MLIR_ENABLE_BINDINGS_PYTHON" true)
    (lib.cmakeBool "MLIR_INSTALL_AGGREGATE_OBJECTS" true)
    (lib.cmakeBool "MLIR_PYTHON_STUBGEN_ENABLED" false)
    (lib.cmakeFeature "CMAKE_INSTALL_PACKAGEDIR" "${placeholder "dev"}/lib/cmake")
  ];

  outputs = [
    "out"
    "dev"
  ];

  meta = llvm.meta // {
    inherit (torch-mlir.meta) maintainers;
  };
}
