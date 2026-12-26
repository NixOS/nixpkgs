{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  mpi,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcircle";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "hpc";
    repo = "libcircle";
    rev = "v${finalAttrs.version}";
    hash = "sha256-uLzWHjJNNvMt7BZlvJXPve8I41qscmyfLS1UQ2w3K2Q=";
  };

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    mpi # For mpicc
    pkg-config
  ];

  propagatedBuildInputs = [ mpi ];

  meta = {
    description = "API for distributing embarrassingly parallel workloads using self-stabilization";
    homepage = "http://hpc.github.io/libcircle/";
    platforms = lib.platforms.linux;
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.markuskowa ];
  };
})
