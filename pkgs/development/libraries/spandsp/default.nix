{
  fetchurl,
  fetchpatch,
  callPackage,
}:

(callPackage ./common.nix { }) rec {
  version = "0.0.6";
  src = fetchurl {
    url = "https://src.fedoraproject.org/lookaside/pkgs/spandsp/spandsp-${version}.tar.gz/897d839516a6d4edb20397d4757a7ca3/spandsp-${version}.tar.gz";
    hash = "sha256-zAU6xn6KxLuZLyWP2U8nWnhy35Wfaod2OWX+q/3MlGU=";
  };
  patches = [
    # https://github.com/freeswitch/spandsp/pull/116
    ./fix-bit-operations-ub.patch

    (fetchpatch {
      url = "https://github.com/freeswitch/spandsp/commit/f7b96b08db148763039cf3459d0e00da9636eb92.patch";
      includes = [
        "spandsp-sim/g1050.c"
        "spandsp-sim/test_utils.c"
      ];
      hash = "sha256-2MmVgyMUK0Zn+mL7IX57Y7brYpgmt4GVlis5/NstuNM=";
    })
    (fetchpatch {
      url = "https://github.com/freeswitch/spandsp/commit/f47bcdc301fbddad44e918939eed1b361882f740.patch";
      hash = "sha256-O+lIC3V92GVFoiHsUQOXkoTN2hJ7v5+LQP7RrAhvwlY=";
    })
  ];
}
