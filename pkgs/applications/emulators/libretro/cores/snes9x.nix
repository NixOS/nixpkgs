{
  lib,
  fetchFromGitHub,
  fetchpatch,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "snes9x";
  version = "0-unstable-2026-05-20";

  src = fetchFromGitHub {
    owner = "snes9xgit";
    repo = "snes9x";
    rev = "f8aff9cbd0ab3ee92679f039298d57b55f9d790e";
    hash = "sha256-4tOXpK2OBY6u5NnuIq5NWT3haOp2y+4BtBlHVAzEuRE=";
  };

  patches = [
    (fetchpatch {
      name = "CVE-2026-134856.patch";
      url = "https://github.com/snes9xgit/snes9x/commit/9a7ccd07e162f724ad36fff54b3dc44b23f3fc8b.patch";
      hash = "sha256-jVcJRGE4bWLmUAf/7LP0UdypgJ6kcSxfjc4PTeYJ0nw=";
    })
  ];

  makefile = "Makefile";
  preBuild = "cd libretro";

  meta = {
    description = "Port of SNES9x git to libretro";
    homepage = "https://github.com/snes9xgit/snes9x";
    license = lib.licenses.unfreeRedistributable;
  };
}
