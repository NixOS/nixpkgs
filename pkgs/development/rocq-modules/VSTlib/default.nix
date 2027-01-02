{
  lib,
  mkCoqDerivation,
  coq,
  compcert,
  VST,
  vcfloat,
  version ? null,
}:

mkCoqDerivation {
  pname = "VSTlib";
  owner = "PrincetonUniversity";
  repo = "VST";
  inherit version;
  defaultVersion = if lib.versions.range "9.1" "9.2" coq.coq-version then "2.15.1" else null;
  release."2.15.1".hash = "sha256-y7WYrbDE0z8IPP5ypBCPpWy4szsyo7ZKt7gFftjVa5E=";
  releaseRev = v: "lib-${v}";

  nativeBuildInputs = [ compcert ];
  propagatedBuildInputs = [
    VST
    vcfloat
  ];

  postUnpack = ''
    sourceRoot+=/lib
  '';
  buildFlags = [ "proof-only" ];

  meta = {
    description = "Verified C library components for the Verified Software Toolchain";
    homepage = "https://github.com/PrincetonUniversity/VST/tree/master/lib";
    license = lib.licenses.bsd2;
    inherit (compcert.meta) platforms;
    badPlatforms = [ lib.systems.inspect.patterns.is32bit ];
    maintainers = [ lib.maintainers.remix7531 ];
  };
}
