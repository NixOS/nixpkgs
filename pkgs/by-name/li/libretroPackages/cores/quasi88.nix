{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "quasi88";
  version = "0-unstable-2026-12-14";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "quasi88-libretro";
    rev = "f1a4c794db12206c8b399e95b3a4285ca3a05443";
    hash = "sha256-a/QZ0Fo3ygbdheSzgK7i+qdV6gwudKE3EIMmQ4CpXU8=";
  };

  makefile = "Makefile";

  hardeningDisable = [ "format" ];

  meta = {
    description = "Port of QUASI88 to libretro (NEC PC-8801)";
    homepage = "https://github.com/libretro/quasi88-libretro";
    # BSD-3-Clause with fmgen and MAME sound code, non-commercial clauses
    license = lib.licenses.unfreeRedistributable;
  };
}
