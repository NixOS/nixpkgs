{
  lib,
  buildPackages,
  mkDerivation,
  bsdSetupHook,
  openbsdSetupHook,
  makeMinimal,
  install,
  tsort,
  lorder,
  rpcgen,
  statHook,
}:

mkDerivation {
  path = "lib/librpcsvc";

  libcMinimal = true;

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    bsdSetupHook
    openbsdSetupHook
    makeMinimal
    install
    tsort
    lorder
    rpcgen
    statHook
  ];

  # NetBSD rpcgen's inline code uses IXDR macros missing from OpenBSD.
  postPatch = ''
    substituteInPlace lib/librpcsvc/Makefile \
      --replace-fail "rpcgen -C -c" "rpcgen -C -i 0 -c"
  '';

  # Without a working preprocessor, rpcgen silently generates empty stubs.
  makeFlags = [ "RPCGEN_CPP=${buildPackages.stdenv.cc.cc}/bin/cpp" ];

  meta = {
    description = "Remote procedure call service library";
    license = lib.licenses.bsd3;
  };
}
