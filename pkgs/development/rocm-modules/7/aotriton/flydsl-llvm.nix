{
  lib,
  fetchFromGitHub,
  python3,
  triton-llvm,
}:

let
  python = python3.withPackages (ps: [
    ps.nanobind
    ps.numpy
    ps.pybind11
  ]);
in
# LLVM/MLIR that aotriton requires its FlyDSL compiler to be built against.
# Upstream builds it with `.ci/runc-build-llvm-tarball.sh`, whose configuration is mirrored here.
(triton-llvm.override {
  buildDocs = false;
  buildMan = false;
  buildTests = false;
  llvmProjectsToBuild = [
    "llvm"
    "lld"
    "mlir"
  ];
}).overrideAttrs
  (old: {
    pname = "aotriton-flydsl-llvm";
    version = "24.0.0-unstable-2026-09-02";

    # See https://github.com/ROCm/aotriton/blob/0.15b/third_party/flydsl-llvm.txt
    src = fetchFromGitHub {
      owner = "ROCm";
      repo = "llvm-project";
      rev = "78302f03ff2523524989bd010a4896101a690330";
      hash = "sha256-40b0tyzR+IGrKrEVi/11hohX4fFv7EMfrZf7gT33qaQ=";
    };

    nativeBuildInputs = [ python ] ++ old.nativeBuildInputs;

    cmakeFlags = old.cmakeFlags ++ [
      (lib.cmakeBool "BUILD_SHARED_LIBS" false)
      (lib.cmakeBool "LLVM_BUILD_LLVM_DYLIB" false)
      (lib.cmakeBool "LLVM_ENABLE_ASSERTIONS" true)
      # Built with -pedantic-errors, which turns the duplicate _LIBCPP_HARDENING_MODE
      # (assertions + cc-wrapper hardening) into an error
      (lib.cmakeBool "LLVM_INCLUDE_BENCHMARKS" false)
      (lib.cmakeBool "LLVM_INCLUDE_EXAMPLES" false)
      (lib.cmakeBool "MLIR_ENABLE_BINDINGS_PYTHON" true)
      (lib.cmakeFeature "MLIR_BINDINGS_PYTHON_NB_DOMAIN" "mlir")
      (lib.cmakeFeature "Python3_EXECUTABLE" python.interpreter)
      (lib.cmakeFeature "nanobind_DIR" "${python3.pkgs.nanobind}/${python3.sitePackages}/nanobind/cmake")
    ];

    # LLVM_ENABLE_ASSERTIONS sets _LIBCPP_HARDENING_MODE itself; the wrapper's definition
    # triggers a redefinition warning per translation unit
    hardeningDisable = [
      "libcxxhardeningextensive"
      "libcxxhardeningfast"
    ];

    # `CMake Error: cannot write to file "/build/source/llvm/build/lib/cmake/mlir/MLIRTargets.cmake": Permission denied`
    postPatch = ''
      chmod +w -R ./mlir
    '';

    postInstall = "";

    meta = old.meta // {
      description = "LLVM/MLIR toolchain used to build the FlyDSL compiler for aotriton";
      homepage = "https://github.com/ROCm/llvm-project";
      maintainers = [ ];
      teams = [ lib.teams.rocm ];
    };
  })
