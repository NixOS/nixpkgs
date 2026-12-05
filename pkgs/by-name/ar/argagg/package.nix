{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  doctest,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "argagg";
  version = "0.4.7";

  src = fetchFromGitHub {
    owner = "vietjtnguyen";
    repo = "argagg";
    rev = finalAttrs.version;
    hash = "sha256-G0PzoKpUyb1MaziLvHgasq98jPODUu4EgPzywRjuIN8=";
  };

  nativeBuildInputs = [
    cmake
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required( VERSION 2.8 )" "cmake_minimum_required(VERSION 3.10)"

    # The bundled doctest is too old for aarch64-darwin
    rm test/doctest.h
    substituteInPlace test/*.cpp \
      --replace-fail '"doctest.h"' '<doctest/doctest.h>'
  '';

  checkInputs = [ doctest ];

  cmakeFlags = [
    # Drop -Werror, newer doctest versions trigger warnings with clang
    (lib.cmakeFeature "ARGAGG_TEST_COMPILE_FLAGS" "-std=c++11")
  ];

  doCheck = true;

  meta = {
    homepage = "https://github.com/vietjtnguyen/argagg";
    description = "Argument Aggregator";
    longDescription = ''
      argagg is yet another C++ command line argument/option parser. It was
      written as a simple and idiomatic alternative to other frameworks like
      getopt, Boost program options, TCLAP, and others. The goal is to achieve
      the majority of argument parsing needs in a simple manner with an easy to
      use API. It operates as a single pass over all arguments, recognizing
      flags prefixed by - (short) or -- (long) and aggregating them into easy to
      access structures with lots of convenience functions. It defers processing
      types until you access them, so the result structures end up just being
      pointers into the original command line argument C-strings.
    '';
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.all;
  };
})
