{
  lib,
  buildLakePackage,
  fetchFromGitHub,
}:

buildLakePackage {
  pname = "lean4-Qq";
  # nixpkgs-update: no auto update
  version = "4.37.0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "leanprover-community";
    repo = "quote4";
    rev = "18f91fdfbd847b5caa9f53cab0431d61a070bb7e";
    hash = "sha256-IphClrQZNOjCAUijNerLwEh+Rlvu7c0rR9dx5sNi8o4=";
  };

  leanPackageName = "Qq";

  meta = {
    description = "Lean 4 compile-time quote and antiquote macros for metaprogramming";
    homepage = "https://github.com/leanprover-community/quote4";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ nadja-y ];
  };
}
