{
  lib,
  buildPythonPackage,
  clangStdenv,
  callPackage,
  fetchFromGitHub,
  cmake,
  lit,
  nanobind,
  ninja,
  python,
  ml-dtypes,
  numpy,
  packaging,
  nix-update-script,
}:

# StableHLO's Python bindings use Clang-specific warning flags.
buildPythonPackage.override { stdenv = clangStdenv; } (
  finalAttrs:
  let
    torch-mlir-llvm = callPackage ./torch-mlir-llvm.nix {
      inherit cmake ninja;
      torch-mlir = finalAttrs.finalPackage;
    };
  in
  {
    pname = "torch-mlir";
    version = "20261101-unstable-2026-12-30";
    pyproject = false;

    src = fetchFromGitHub {
      owner = "llvm";
      repo = "torch-mlir";
      rev = "ef8807b6cfc9a0539453febb96558bbce20f7b9e";
      fetchSubmodules = true;
      hash = "sha256-1s5Udn66cOPpmEEQwXUGrxdvWNyGUOByENAUH3iJ/w8=";
    };

    requiredSystemFeatures = [ "big-parallel" ];

    nativeBuildInputs = [
      cmake
      ninja
      nanobind
    ];

    buildInputs = [ torch-mlir-llvm ];

    dependencies = [
      ml-dtypes
      numpy
      packaging
    ];

    cmakeFlags = [
      (lib.cmakeFeature "MLIR_DIR" "${torch-mlir-llvm.dev}/lib/cmake/mlir")
      (lib.cmakeFeature "LLVM_DIR" "${torch-mlir-llvm.dev}/lib/cmake/llvm")
      (lib.cmakeFeature "LLVM_TOOLS_INSTALL_DIR" "bin")
      (lib.cmakeFeature "LLVM_EXTERNAL_LIT" "${lit}/bin/.lit-wrapped")
      (lib.cmakeBool "TORCH_MLIR_INCLUDE_TESTS" false)
    ];

    postInstall = ''
      mkdir -p "$out/${python.sitePackages}"
      mv "$out/python_packages/torch_mlir/torch_mlir" "$out/${python.sitePackages}/"
      ln -s "$out/bin/torch-mlir-opt" "$out/${python.sitePackages}/torch_mlir/_mlir_libs/"
    '';

    pythonImportsCheck = [
      "torch_mlir.ir"
      "torch_mlir.dialects.torch"
    ];

    postInstallCheck = ''
      "$out/bin/torch-mlir-opt" --show-dialects | grep -w torch
    '';

    passthru = {
      llvm = torch-mlir-llvm;
      updateScript = nix-update-script {
        extraArgs = [ "--version=branch" ];
      };
    };

    meta = {
      description = "Support from the PyTorch ecosystem to the MLIR ecosystem";
      homepage = "https://github.com/llvm/torch-mlir";
      license =
        with lib.licenses;
        OR [
          (WITH asl20 llvm-exception)
          bsd3
        ];
      mainProgram = "torch-mlir-opt";
      maintainers = with lib.maintainers; [ rcoeurjoly ];
    };
  }
)
