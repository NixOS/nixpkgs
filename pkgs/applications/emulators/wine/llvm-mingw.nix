{
  lib,
  buildEnv,
  llvmPackages_23,
  lndir,
  pkgsCross,
  stdenvNoCC,
}:

let
  mingwPkgsCross = [
    pkgsCross.mingw-ucrt-i686-llvm
    pkgsCross.mingw-ucrt-x86_64-llvm
    pkgsCross.mingw-ucrt-aarch64
    pkgsCross.mingw-ucrt-arm64ec
  ];

  mkSysroot =
    cross:
    let
      # FIXME:  Using `llvmPackages_23` due to bugs in ARM64EC support. Once LLVM 23 is the default, use `llvmPackages`.
      inherit (cross.llvmPackages_23) stdenv;
      inherit (cross.windows) pthreads;
      triple = cross.stdenv.hostPlatform.config;
    in
    buildEnv {
      name = "${triple}-sysroot";

      paths = [
        pthreads
        stdenv.cc
        stdenv.cc.bintools
        stdenv.cc.libc
        stdenv.cc.libcxx
      ];

      pathsToLink = [
        "/bin"
        "/include"
        "/lib"
      ];
      ignoreCollisions = true;
    };
in
stdenvNoCC.mkDerivation {
  pname = "llvm-mingw";
  version = llvmPackages_23.release_version;

  strictDeps = true;

  nativeBuildInputs = [ lndir ];

  sysroots = lib.listToAttrs (
    map (pkgs: {
      name = pkgs.stdenv.hostPlatform.config;
      value = mkSysroot pkgs;
    }) mingwPkgsCross
  );

  buildCommand = ''
    mkdir -p "$out/bin"
    for sysroot in "''${!sysroots[@]}"; do
      mkdir -p "$out/$sysroot"
      lndir ''${sysroots[$sysroot]} "$out/$sysroot"
      mv "$out/$sysroot/bin"/$sysroot* "$out/bin"
    done

    lndir ${llvmPackages_23.lld}/bin "$out/bin"
  '';

  __structuredAttrs = true;

  meta = {
    description = "LLVM-based MinGW toolchain for building Wine";
    inherit (llvmPackages_23.llvm.meta) license;
    inherit (llvmPackages_23.llvm.meta) platforms;
  };
}
