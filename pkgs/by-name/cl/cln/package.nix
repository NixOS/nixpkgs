{
  lib,
  gccStdenv,
  fetchurl,
  gmp,
}:

gccStdenv.mkDerivation rec {
  pname = "cln";
  version = "1.3.8";

  src = fetchurl {
    url = "${meta.homepage}cln-${version}.tar.bz2";
    sha256 = "sha256-tXq/AZPmN7ZRvCNyowT9EkFOu2NXr95sPEs4gS6I4I8=";
  };

  buildInputs = [ gmp ];

  # On Darwin GCC with `-g` will run `dsymutil` and then for some reason LLVM as of version 23
  # will crash with a SIGILL on that (possible upstream LLVM bug since it showed up post-23 bump)
  env = lib.optionalAttrs gccStdenv.hostPlatform.isDarwin {
    CXXFLAGS = "-O2";
  };

  meta = {
    description = "C/C++ library for numbers, a part of GiNaC";
    mainProgram = "pi";
    homepage = "https://www.ginac.de/CLN/";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.unix; # Once had cygwin problems
  };
}
