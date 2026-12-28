{
  lib,
  buildLakePackage,
  fetchFromGitHub,
}:

buildLakePackage {
  pname = "lean4-plausible";
  # nixpkgs-update: no auto update
  version = "4.37.0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "leanprover-community";
    repo = "plausible";
    rev = "a8bf4891aaf66ddc65658bd750547a9bf92d24e9";
    hash = "sha256-DHorlYSWyizvqKbUWr3PNp71u/TvGlAVQd9cCv6OdjU=";
  };

  leanPackageName = "plausible";

  meta = {
    description = "Property-based testing framework for Lean 4";
    homepage = "https://github.com/leanprover-community/plausible";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ nadja-y ];
  };
}
