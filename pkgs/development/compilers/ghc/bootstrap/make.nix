# The configure and make build of each GHC after 6.2.2 that still has one,
# with the GHC before it as the bootstrapping compiler.  A link passes its
# version, tarball hash, boot compiler, mk/build.mk and the C flags for
# configure's test programs, and any other mkDerivation arguments it needs.
{
  lib,
  stdenv,
  fetchurl,
  perl,
  versionCheckHook,
  chainMeta,
}:

{
  version,
  hash,
  boot,
  srcExtension ? "bz2",
  buildMk ? null,
  # configure's test programs are C of the release's time, which a current
  # gcc rejects
  configureCFlags,
  configureFlags ? [ ],
  ...
}@args:

stdenv.mkDerivation (
  {
    pname = "ghc";
    inherit version;

    src = fetchurl {
      url = "https://downloads.haskell.org/~ghc/${version}/ghc-${version}-src.tar.${srcExtension}";
      inherit hash;
    };

    postPatch = ''
      patchShebangs .
    ''
    + lib.optionalString (buildMk != null) ''
      cp ${buildMk} mk/build.mk
    '';

    __structuredAttrs = true;
    strictDeps = true;

    nativeBuildInputs = [
      perl
      boot
    ];
    nativeInstallCheckInputs = [ versionCheckHook ];

    # The boot compiler and the programs it links are non-PIE (6.2.2/boot.nix)
    env = boot.nonPie;

    # From 8.4, configure takes the C compiler as CC, and from 8.8 the boot
    # compiler as GHC.  The installed compiler runs gcc by the path given.
    configureFlags = [
      ((if lib.versionOlder version "8.8" then "--with-ghc=" else "GHC=") + lib.getExe boot)
      ((if lib.versionOlder version "8.4" then "--with-gcc=" else "CC=") + lib.getExe stdenv.cc)
      "CFLAGS=${configureCFlags}"
    ]
    ++ configureFlags;

    doInstallCheck = true;

    versionCheckProgramArg = "--numeric-version";

    passthru = {
      inherit (boot) nonPie;
      inherit boot;
      # What Nixpkgs' Haskell package sets ask of a compiler
      targetPrefix = "";
      haskellCompilerName = "ghc-${version}";
      enableShared = false;
    };

    meta = chainMeta // {
      description = "Glasgow Haskell Compiler ${version}, bootstrapped from source through GHC 6.2.2";
      license = lib.licenses.bsd3;
      mainProgram = "ghc";
    };
  }
  // removeAttrs args [
    "version"
    "hash"
    "boot"
    "srcExtension"
    "buildMk"
    "configureCFlags"
    "configureFlags"
  ]
)
