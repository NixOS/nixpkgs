{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  setuptools,
  cython,
  slurm,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyslurm";
  version = "26.05.0";
  pyproject = true;

  src = fetchFromGitHub {
    repo = "pyslurm";
    owner = "PySlurm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0RiQrK+NO85MyF7nCsSMbAnbHFl7Zi+hqNrdGYDyaLw=";
  };

  nativeBuildInputs = [ setuptools ];

  buildInputs = [
    cython
    slurm
  ];

  env = {
    SLURM_LIB_DIR = "${lib.getLib slurm}/lib";
    SLURM_INCLUDE_DIR = "${lib.getDev slurm}/include";
  };

  # Test cases need /etc/slurm/slurm.conf and require a working slurm installation
  doCheck = false;

  meta = {
    homepage = "https://github.com/PySlurm/pyslurm";
    description = "Python bindings to Slurm";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    # setup.py rejects any Slurm release other than the one it was written for
    broken =
      lib.versions.majorMinor finalAttrs.version
      != lib.versions.majorMinor (lib.replaceStrings [ "-" ] [ "." ] slurm.version);
  };
})
