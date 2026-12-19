{
  lib,
  buildPythonPackage,
  fetchPypi,
  python,
  stdenv,
  autoPatchelfHook,
  numpy,
  colorama,
  cffi,
  dill,
  pydantic,
  rich,
  setuptools,
}:

let
  # quadrants is a Taichi fork that only publishes manylinux wheels; there is
  # no source distribution. See https://pypi.org/project/quadrants/#files
  interpreter = "cp${lib.replaceStrings [ "." ] [ "" ] python.pythonVersion}";

  supportedInterpreters = [
    "cp312"
    "cp313"
    "cp314"
  ];

  wheelPlatforms = {
    x86_64-linux = "manylinux_2_27_x86_64.manylinux_2_28_x86_64";
    aarch64-linux = "manylinux_2_27_aarch64.manylinux_2_34_aarch64";
  };

  hashes = {
    x86_64-linux = {
      cp312 = "sha256-hE1gqtzM2JR8j9FMn6JZMqsqquN8ClKlQia14cr+qsU=";
      cp313 = "sha256-EAuHGzFMRJ9PFq8dLpBwFxmUiRxGPDsaeSi3VZ8Mkek=";
      cp314 = "sha256-aREgsQ4QG+ILL1KGoKoxM1/9qNUI2NCRAPLdxp9MMRk=";
    };
    aarch64-linux = {
      cp312 = "sha256-9dAPUvj7R+F9Hmd1+mO67/eC5tgc/ukiFI2owSry7gQ=";
      cp313 = "sha256-CbO8g+fcwL5gfQf3kWJddf9u8WvjCI6UBOlJA8CtG8k=";
      cp314 = "sha256-N/zkvsBgDsdko9wkzFSxl/ZmjIYvutc2nUjVk6wQLZY=";
    };
  };

  wheelPlatform = wheelPlatforms.${stdenv.hostPlatform.system} or null;

  supported = wheelPlatform != null && builtins.elem interpreter supportedInterpreters;
in
buildPythonPackage (finalAttrs: {
  pname = "quadrants";
  version = "1.4.0";
  format = "wheel";

  # Upstream ships no wheel for Python < 3.12 or outside these two Linux
  # platforms.
  disabled = !supported;

  src =
    if supported then
      fetchPypi {
        inherit (finalAttrs) pname version;
        format = "wheel";
        dist = interpreter;
        python = interpreter;
        abi = interpreter;
        platform = wheelPlatform;
        hash = hashes.${stdenv.hostPlatform.system}.${interpreter};
      }
    else
      null;

  nativeBuildInputs = [ autoPatchelfHook ];

  dependencies = [
    numpy
    colorama
    cffi
    dill
    pydantic
    rich
    setuptools
  ];

  pythonImportsCheck = [ "quadrants" ];

  meta = {
    description = "Compiler for high-performance physics simulation, forked from Taichi";
    homepage = "https://github.com/Genesis-Embodied-AI/quadrants";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.fluffy-den ];
    platforms = lib.platforms.linux;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
