{
  lib,
  fetchFromGitHub,
  python3Packages,
  zlib,
  nix-update-script,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "davinci";
  version = "1.4.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "IHP-GmbH";
    repo = "davinci";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bFZL0bKwNcOBvUm44jddC2CCfzlvNNdBgKi1RPbbYSA=";
  };

  sourceRoot = "${finalAttrs.src.name}/python";

  # Ensure portable x86-64 binaries instead of -march=native, and
  # work around missing <climits> include in calibrate.cpp with newer GCC.
  env = {
    DAVINCI_MARCH = "generic";
    NIX_CFLAGS_COMPILE = "-include climits";
  };

  build-system = with python3Packages; [
    setuptools
    wheel
    cython
  ];

  buildInputs = [
    zlib
  ];

  dependencies = with python3Packages; [
    numpy
  ];

  pythonImportsCheck = [ "davinci" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Hierarchical DRC engine for large IC layouts";
    homepage = "https://github.com/IHP-GmbH/davinci";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ MrAbhi19 ];
  };
})
