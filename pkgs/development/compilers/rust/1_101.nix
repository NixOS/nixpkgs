# New rust versions should first go to staging.
# Things to check after updating:
# 1. Rustc should produce rust binaries on x86_64-linux, aarch64-linux and x86_64-darwin:
#    i.e. nix-shell -p fd or @GrahamcOfBorg build fd on github
#    This testing can be also done by other volunteers as part of the pull
#    request review, in case platforms cannot be covered.
# 2. The LLVM version used for building should match with rust upstream.
#    Check the version number in the src/llvm-project git submodule in:
#    https://github.com/rust-lang/rust/blob/<version-tag>/.gitmodules

# Note: The way this is structured is:
# 1. Import default.nix, and apply arguments as needed for the file-defined function
# 2. Implicitly, all arguments to this file are applied to the function that is imported.
#    if you want to add an argument to default.nix's top-level function, but not the function
#    it instantiates, add it to the `removeAttrs` call below.
{
  stdenv,
  lib,
  newScope,
  callPackage,
  pkgsBuildTarget,
  pkgsBuildBuild,
  pkgsBuildHost,
  pkgsHostTarget,
  pkgsTargetTarget,
  makeRustPlatform,
  wrapRustcWith,
  llvmPackages_23,
  llvm,
  cargo-auditable,
  wrapCCWith,
  overrideCC,
  fetchpatch,
}@args:
let
  llvmSharedFor =
    pkgSet:
    pkgSet.llvmPackages_23.libllvm.override (
      {
        enableSharedLibraries = true;
      }
      // lib.optionalAttrs (stdenv.targetPlatform.useLLVM or false) {
        # Force LLVM to compile using clang + LLVM libs when targeting pkgsLLVM
        stdenv = pkgSet.stdenv.override {
          allowedRequisites = null;
          cc = pkgSet.pkgsBuildHost.llvmPackages_23.clangUseLLVM;
        };
      }
    );
in
import ./default.nix
  {
    rustcVersion = "1.101.0";
    rustcSha256 = "sha256-g9pKW/4vTnmC4Dz3uoAwBqbn0oihx7bYqY68sutaDt8=";

    llvmSharedForBuild = llvmSharedFor pkgsBuildBuild;
    llvmSharedForHost = llvmSharedFor pkgsBuildHost;
    llvmSharedForTarget = llvmSharedFor pkgsBuildTarget;
    llvmPackages = llvmPackages_23;

    inherit cargo-auditable;

    # For use at runtime
    llvmShared = llvmSharedFor pkgsHostTarget;

    # Note: the version MUST be the same version that we are building. Upstream
    # ensures that each released compiler can compile itself:
    # https://github.com/NixOS/nixpkgs/pull/351028#issuecomment-2438244363
    bootstrapVersion = "1.101.0";

    # fetch hashes by running `print-hashes.sh ${bootstrapVersion}`
    bootstrapHashes = {
      i686-unknown-linux-gnu = "7dcf69753647872a5f50cf081f95d6b7c4881824bab8a35d4cf78f892977406b";
      x86_64-unknown-linux-gnu = "1b475e3379079ae73240afe6dac0bef2c2319a8d999cd5a8f7eea708b59168fd";
      x86_64-unknown-linux-musl = "f3889f6e1df55553e80811b6fafbc46f0d6ef60be637aca0ba787b63199353d4";
      arm-unknown-linux-gnueabihf = "abd804cb80fa6a0f60e21c92ab13dce29cfb75259e85734ceddbe4627ec45a7d";
      armv7-unknown-linux-gnueabihf = "17a8890beaf1168b48b8c64d6957d93723cfe7ed434a6f80649bc8842efa0be4";
      aarch64-unknown-linux-gnu = "d0f91aacd377d8f16d4b8eb6bb22e82bba763ac55764bcce113c94c10704e4f7";
      aarch64-unknown-linux-musl = "22533e9584814eb24338a04460ed158b228492e0c805e6b2a5103ca444341353";
      x86_64-apple-darwin = "3da994617efc98c3c440257e1791ef0cce94c7eac314d5e6bdadcaa8baa1be49";
      aarch64-apple-darwin = "14542a187258f8635fb61a0b37efed2df5b02026fe1fa09f35be7e2187c694b4";
      powerpc64-unknown-linux-gnu = "59e7f537be1d76fd6e159969490dcef8b8f4c3e290d11ed9438b23c2375e8679";
      powerpc64le-unknown-linux-gnu = "2e3436acb6933d9c0118f4a481da21f5dc16d36c9f470e9ea589ee8497357247";
      powerpc64le-unknown-linux-musl = "3d9e944b00aa51061c7b57c39b08c23fc1dd993e1c5371e4a3d0ed8706a8cbe9";
      riscv64gc-unknown-linux-gnu = "9099d93e2fb6d7f75e5291da1fce517642a3758f4031006e680d0f99566843e7";
      s390x-unknown-linux-gnu = "0afa10c091a5435b088313ae4c228862d46971121a4e6c9b3018c011871144ad";
      loongarch64-unknown-linux-gnu = "74b77efbf6a48fa0f27eabb1dca6d8bebe20b019bd8ac7bc6863cbec69cd6c92";
      loongarch64-unknown-linux-musl = "198a336b7ddf7c3d5fbc56be350886f926e18bc0e4212785f74658f7eecb3045";
      x86_64-unknown-freebsd = "9bae5c0ca18e5d5c8e830e17baa646d0d3fefd6a4773a53096d526a29ee5a50d";
    };

    selectRustPackage = pkgs: pkgs.rust_1_101;

    rustcPatches = [
      # remove when upgrading to 1.102.0
      # https://github.com/rust-lang/rust/pull/168136
      (fetchpatch {
        name = "rustc-fix-documenting-atomic-for-non-atomic-targets.patch";
        url = "https://github.com/rust-lang/rust/commit/4f3a83440c09610ac54363df3db2f67fe93eeb84.patch";
        hash = "sha256-LeFiiucA8QHUpNrB8rpFJlnKGmlFO/ARZ0LCce/zIR0=";
      })
    ];
  }

  (
    removeAttrs args [
      "llvmPackages_23"
      "llvm"
      "wrapCCWith"
      "overrideCC"
      "pkgsHostTarget"
      "fetchpatch"
      "cargo-auditable"
    ]
  )
