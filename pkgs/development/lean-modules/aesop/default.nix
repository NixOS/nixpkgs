{
  lib,
  buildLakePackage,
  fetchFromGitHub,
  batteries,
}:

buildLakePackage {
  pname = "lean4-aesop";
  # nixpkgs-update: no auto update
  version = "4.37.0-unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "leanprover-community";
    repo = "aesop";
    rev = "ca855b22e68cfea2e5c1c10cc7df40ed293e1cc2";
    hash = "sha256-YqqSmoLdkw6KVgauWirXLRJCtMhkrxKs0pWUeWHVaC8=";
  };

  leanPackageName = "aesop";
  leanDeps = [ batteries ];

  meta = {
    description = "White-box automation for Lean 4";
    homepage = "https://github.com/leanprover-community/aesop";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ nadja-y ];
  };
}
