# GHC 6.2.2 built by its own configure and make, with stage 3 as the
# bootstrapping compiler: unregisterised via C, without GHCi, the native code
# generator or profiling (build.mk).
#
# A current toolchain still needs the runtime patches, the HTYPE_* block that
# configure no longer produces, C flags for 2004 C, -D_GNU_SOURCE for struct
# ucred, glibc's execvpe in place of the libraries' own, and GMP 6.1.2.  The
# tarball's generated parsers are newer than their grammars, so happy is not
# needed.
#
# The installed runtime system also gets GHC 6.4's fix for the compacting
# collector on 64-bit platforms (rts-compact-x86_64.patch), which the chain
# itself never runs.
{
  lib,
  stdenv,
  perl,
  replaceVars,
  versionCheckHook,
  chainFiles,
  gmp,
  tree,
  boot,
  chainMeta,
}:

let
  inherit (stdenv.hostPlatform.parsed) cpu kernel;
  platform = "${cpu.name}-unknown-${kernel.name}";
in
stdenv.mkDerivation {
  pname = "ghc";
  version = "6.2.2";

  inherit (tree) src;

  patches = [
    ./rts-compact-x86_64.patch
    ./execvpe-glibc.patch
    (replaceVars ./rts-package-conf.patch { gmp = lib.getLib gmp; })
    ./fptools-make-errors.patch
    # Haskell source that clang preprocesses as GNU cpp does, and C that it
    # compiles
    ./clang-cpp.patch
    ./lndir-varargs.patch
  ]
  # 6.2.2 predates AArch64 and RISC-V: its configure entries and the runtime's
  # heap address
  ++ lib.optionals (stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isRiscV64) [
    ./configure-aarch64-riscv64.patch
    ./rts-heap-base-aarch64-riscv64.patch
  ]
  # and knows FreeBSD only on Alpha and i386, and FreeBSD's mmap moves the
  # runtime's heap address
  ++ lib.optionals stdenv.hostPlatform.isFreeBSD [
    ./configure-x86_64-freebsd.patch
    ./rts-mmap-exact-freebsd.patch
  ];

  # The chain's runtime patches come first
  prePatch = ''
    prependToVar patches ${chainFiles}/rts/patches/*.patch
  '';

  postPatch = ''
    patchShebangs .
    cp ${./build.mk} mk/build.mk
  '';

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    perl
    boot
  ];
  buildInputs = [ gmp ];
  nativeInstallCheckInputs = [ versionCheckHook ];

  env = boot.nonPie;

  # The installed compiler runs the C compiler by the path given here.  On
  # FreeBSD, lib.getExe stdenv.cc names a program the wrapper does not have.
  configureFlags = [
    "--with-ghc=${lib.getExe boot}"
    "--with-gcc=${stdenv.cc}/bin/cc"
    "--host=${platform}"
    "--build=${platform}"
    "--target=${platform}"
  ];

  postConfigure = ''
    cc -O -w -o gen-htypes ${chainFiles}/tools/gen-htypes.c
    ./gen-htypes >> mk/config.h
  '';

  preBuild = ''
    ulimit -s hard
  '';

  doInstallCheck = true;

  versionCheckProgramArg = "--numeric-version";

  passthru = { inherit (boot) nonPie; };

  meta = chainMeta // {
    description = "Glasgow Haskell Compiler 6.2.2, bootstrapped from source through Hugs and MicroHs";
    license = lib.licenses.bsd3;
    mainProgram = "ghc";
  };
}
