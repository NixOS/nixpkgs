{
  lib,
  stdenv,
  fetchurl,
  perl,
  zlib,
  buildPackages,
  makeBinaryWrapper,
  callPackage,
}:

stdenv.mkDerivation rec {
  name = "${passthru.pname}-${passthru.version}";

  passthru = {
    pname = "hspell";
    version = "1.4";
    tests.dictionary-lookup = callPackage ./test-dictionary-lookup.nix { };
  };

  env.PERL_USE_UNSAFE_INC = "1";

  src = fetchurl {
    url = "${meta.homepage}${name}.tar.gz";
    hash = "sha256-cxD11YdA0h1tIVwReWWGAu99qXqBa8FJfIdkvpeqvqM=";
  };

  # out: hspell commands (wrapped to find dict); lib: libhspell.a;
  # dev: headers; dict: the Hebrew dictionary. Linking libhspell (dev, lib)
  # must not pull in the commands or the dictionary.
  outputs = [
    "out"
    "lib"
    "dev"
    "dict"
  ];
  propagatedBuildOutputs = [ "lib" ];
  outputChecks = {
    lib.disallowedReferences = [
      "out"
      "dict"
    ];
    dev.disallowedReferences = [
      "out"
      "dict"
    ];
  };

  patches = [
    ./remove-shared-library-checks.patch
    # Search $XDG_DATA_HOME and $XDG_DATA_DIRS for hspell/hebrew.wgz instead of
    # using a compiled-in path, and report no dictionary when it is not found.
    # Programs linking libhspell (e.g. enchant) then offer Hebrew only when
    # the dictionary is installed, like aspell and hunspell dictionaries, and
    # do not pull it into their closure.
    ./find-dictionary-in-xdg-data-dirs.patch
  ];

  postPatch = "patchShebangs .";
  preBuild = lib.optionalString (stdenv.hostPlatform != stdenv.buildPlatform) ''
    make CC='${buildPackages.stdenv.cc}/bin/cc -I${lib.getDev buildPackages.zlib}/include -L${buildPackages.zlib}/lib' find_sizes
    mv find_sizes find_sizes_build
    make clean

    substituteInPlace Makefile --replace "./find_sizes" "./find_sizes_build"
    substituteInPlace Makefile --replace "ar cr" "${lib.getBin stdenv.cc.bintools.bintools}/bin/${stdenv.cc.targetPrefix}ar cr"
    substituteInPlace Makefile --replace "ranlib" "${lib.getBin stdenv.cc.bintools.bintools}/bin/${stdenv.cc.targetPrefix}ranlib"
    substituteInPlace Makefile --replace "STRIP=strip" "STRIP=${lib.getBin stdenv.cc.bintools.bintools}/bin/${stdenv.cc.targetPrefix}strip"
  '';
  postInstall = ''
    patchShebangs --update $out/bin/multispell
    moveToOutput share/hspell "$dict"
    wrapProgram $out/bin/hspell --suffix XDG_DATA_DIRS : "$dict/share"
  '';
  nativeBuildInputs = [
    makeBinaryWrapper
    perl
    zlib
  ];
  buildInputs = [
    perl
    zlib
  ];

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Hebrew spell checker";
    homepage = "http://hspell.ivrix.org.il/";
    platforms = lib.platforms.all;
    license = lib.licenses.gpl2;
    # The dictionary is a separate output so that libraries can link libhspell
    # without it; installing hspell itself should still give a working setup.
    outputsToInstall = [
      "out"
      "dict"
    ];
  };
}
