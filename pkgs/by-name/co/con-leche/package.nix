{
  lib,
  leanPackages,
  fetchFromGitHub,
}:

leanPackages.buildLakePackage {
  pname = "con-leche";
  version = "0-unstable-2026-12-15";

  isLibrary = false;

  src = fetchFromGitHub {
    owner = "leanprover";
    repo = "con-leche";
    # Make sure https://github.com/leanprover/con-leche/blob/${rev}/lean-toolchain matches our `lean4`
    rev = "61dd3abd7ed891256ca75f5033a3653f2f3d0179";
    hash = "sha256-R+YL3cuT7pILV5ugQs+Uh2ssU8iaPYkCcemy3uKr6gM=";
  };

  buildTargets = [ "con-leche" ];

  meta = {
    description = "External lean checker with a proof of consistency";
    license = lib.licenses.asl20;
    homepage = "https://github.com/leanprover/con-leche";
    maintainers = with lib.maintainers; [
      alejo7797
      stephen-huan
    ];
  };
}
