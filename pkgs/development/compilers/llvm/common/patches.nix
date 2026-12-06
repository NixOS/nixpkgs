{
  "clang/gnu-install-dirs.patch" = [
    {
      after = "22";
      path = ../22;
    }
    {
      after = "19";
      before = "22";
      path = ../19;
    }
  ];
  "clang/purity.patch" = [
    {
      path = ../18;
    }
  ];
  "lld/gnu-install-dirs.patch" = [
    {
      path = ../18;
    }
  ];
  "lld/initialize-symbol-fields.patch" = [
    {
      before = "19";
      path = ../18;
    }
    {
      after = "19";
      before = "20";
      path = ../19;
    }
    {
      after = "20";
      before = "22";
      path = ../20;
    }
  ];
  "lldb/backport-ParseTrieEntries-fixes.patch" = [
    {
      before = "22";
      path = ../18;
    }
    {
      after = "22";
      before = "23";
      path = ../22;
    }
  ];
  "lldb/gnu-install-dirs.patch" = [
    {
      before = "23";
      path = ../18;
    }
    {
      after = "23";
      path = ../23;
    }
  ];
  "llvm/align-__linkedit-entries-to-pointer-size.patch" = [
    {
      before = "22";
      path = ../18;
    }
    {
      after = "22";
      before = "23";
      path = ../22;
    }
  ];
  "llvm/backport-darwin-triple-parsing.patch" = [
    {
      after = "18";
      before = "21";
      path = ../18;
    }
    {
      after = "21";
      path = ../21;
    }
  ];
  "llvm/backport-minimal-arm64e_x1-support.patch" = [
    {
      after = "18";
      before = "19";
      path = ../18;
    }
    {
      after = "19";
      before = "20";
      path = ../19;
    }
    {
      after = "20";
      before = "22";
      path = ../20;
    }
    {
      after = "22";
      path = ../22;
    }
  ];
  "llvm/get-rid-of-incorrect-std-template-specializations.patch" = [
    {
      before = "22";
      path = ../18;
    }
  ];
  "llvm/gnu-install-dirs.patch" = [
    {
      after = "23";
      path = ../23;
    }
    {
      after = "22";
      before = "23";
      path = ../22;
    }
    {
      after = "21";
      before = "22";
      path = ../21;
    }
    {
      after = "20";
      before = "21";
      path = ../20;
    }
    {
      before = "20";
      path = ../18;
    }
  ];
  "llvm/gnu-install-dirs-polly.patch" = [
    {
      after = "20";
      path = ../20;
    }
    {
      before = "20";
      path = ../18;
    }
  ];
  "llvm/llvm-exegesis-timeout.patch" = [
    {
      after = "17";
      path = ../17;
    }
  ];
  "llvm/llvm-lit-cfg-add-libs-to-dylib-path.patch" = [
    {
      after = "24";
      path = ../24;
    }
    {
      before = "24";
      path = ../18;
    }
  ];
  "llvm/llvm-textapi-separate-arch-name-enum-label.patch" = [
    {
      before = "22";
      path = ../18;
    }
  ];
  "llvm/lit-shell-script-runner-set-dyld-library-path.patch" = [
    {
      after = "22";
      path = ../22;
    }
    {
      path = ../18;
      before = "22";
    }
  ];
  "llvm/polly-lit-cfg-add-libs-to-dylib-path.patch" = [
    {
      path = ../18;
    }
  ];
  "compiler-rt/X86-support-extension.patch" = [
    {
      path = ../18;
    }
  ];
  "compiler-rt/armv6-scudo-libatomic.patch" = [
    {
      after = "19";
      path = ../19;
    }
    {
      before = "19";
      path = ../18;
    }
  ];
  "compiler-rt/normalize-var.patch" = [
    {
      path = ../18;
    }
  ];
  "openmp/fix-find-tool.patch" = [
    {
      before = "19";
      path = ../18;
    }
  ];
  "openmp/run-lit-directly.patch" = [
    {
      path = ../18;
    }
  ];
  "mlir/mlir-add-include-cstdint.patch" = [
    {
      after = "18";
      before = "19";
      path = ../18;
    }
    {
      after = "19";
      before = "20";
      path = ../19;
    }
  ];
  "mlir/mlir-tablegen-imported-target.patch" = [
    {
      before = "19";
      path = ../18;
    }
    {
      after = "19";
      before = "21";
      path = ../19;
    }
    {
      after = "21";
      path = ../21;
    }
  ];
  "flang/warn-on-fbuiltin-and-fno-builtin.patch" = [
    {
      after = "20";
      before = "22";
      path = ../21;
    }
  ];
  "flang/accept-and-ignore-some-gfortran-optimization-flags.patch" = [
    {
      after = "20";
      before = "22";
      path = ../21;
    }
  ];
  "flang/use-xflang-in-diagnostics.patch" = [
    {
      after = "20";
      before = "22";
      path = ../21;
    }
  ];
}
