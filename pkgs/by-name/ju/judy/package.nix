{
  lib,
  stdenv,
  fetchurl,
  pkgsBuildBuild,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "judy";
  version = "1.0.5";

  src = fetchurl {
    url = "mirror://sourceforge/judy/Judy-${finalAttrs.version}.tar.gz";
    sha256 = "1sv3990vsx8hrza1mvq3bhvv9m6ff08y4yz7swn6znszz24l0w6j";
  };

  nativeBuildInputs = [ autoreconfHook ];
  depsBuildBuild = [ pkgsBuildBuild.stdenv.cc ];
  strictDeps = true;
  __structuredAttrs = true;

  patches = [
    ./cross.patch
    ./no-struct-hack.patch
    # Fix reproducible timestamps.
    ./fix-source-date.patch
  ];

  # Disable parallel builds as manpages lack some dependencies:
  #    ../tool/jhton ext/JudyHS_funcs_3.htm | grep -v '^[   ]*$' | sed -e 's/\.C//' > man/man3/JudyHS_funcs
  #    make[2]: *** No rule to make target 'man/man3/JSLD', needed by 'all-am'.  Stop.
  # Let's wait for the upstream fix similar to https://sourceforge.net/p/judy/patches/4/
  enableParallelBuilding = false;

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    make -C test check-TESTS
    runHook postCheck
  '';

  outputs = [
    "out"
    "man"
    "dev"
  ];

  meta = {
    homepage = "https://judy.sourceforge.net/";
    license = lib.licenses.lgpl21Plus;
    description = "State-of-the-art C library that implements a sparse dynamic array";
    platforms = lib.platforms.unix;
  };
})
