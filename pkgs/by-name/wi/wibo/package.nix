{
  lib,
  pkgsi686Linux,
}:

let
  inherit (pkgsi686Linux)
    cmake
    fetchFromGitHub
    fetchzip
    mimalloc
    srcOnly
    stdenv
    unzip
    ;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wibo";
  version = "0.7.0";

  src = fetchFromGitHub {
    owner = "decompals";
    repo = "wibo";
    rev = finalAttrs.version;
    hash = "sha256-PEqfvpS3p8Zooee7k59SN2UiSZWfITuB/VULIrfup4w=";
  };

  nativeBuildInputs = [
    cmake
    unzip
  ];

  buildInputs = [
    mimalloc
  ];

  cmakeFlags = [
    (lib.cmakeFeature "FETCHCONTENT_TRY_FIND_PACKAGE_MODE" "ALWAYS")
  ];

  doCheck = false;
  # Test step from https://github.com/decompals/wibo/blob/main/.github/workflows/ci.yml
  checkPhase =
    let
      gc = srcOnly {
        name = "GC_WII_COMPILERS";
        src = fetchzip {
          url = "https://files.decomp.dev/compilers_20230715.zip";
          hash = "sha256-IX3byvEUVJB6Rmc+NqO9ZNt1jl95nQpEIqxbHI+uUio=";
          stripRoot = false;
        };
        meta.license = lib.licenses.unfree;
      };
    in
    lib.optionalString finalAttrs.finalPackage.doCheck ''
      MWCIncludes=../test ./wibo ${gc}/GC/2.7/mwcceppc.exe -c ../test/test.c
      file test.o | grep "ELF 32-bit"
    '';

  meta = {
    description = "Quick-and-dirty wrapper to run 32-bit windows EXEs on linux";
    longDescription = ''
      A minimal, low-fuss wrapper that can run really simple command-line
      32-bit Windows binaries on Linux - with less faff and less dependencies
      than WINE.
    '';
    homepage = "https://github.com/decompals/WiBo";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ r-burns ];
    platforms = [ "i686-linux" ];
    mainProgram = "wibo";
  };
})
