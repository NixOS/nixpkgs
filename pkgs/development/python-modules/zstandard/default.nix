{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  isPyPy,
  cffi,
  packaging,
  setuptools,
  hypothesis,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "zstandard";
  version = "0.26.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "indygreg";
    repo = "python-zstandard";
    tag = finalAttrs.version;
    hash = "sha256-5Iswxb0k2i7Yx9GEk7Z312/CDJK/G8ZxZz/DCeLSFkI=";
  };

  build-system = [
    packaging
    setuptools
  ]
  ++ lib.optionals (!isPyPy) [
    cffi
  ];

  optional-dependencies = {
    cffi = lib.optionals (!isPyPy) [ cffi ];
  };

  # python-zstandard depends on unstable zstd C APIs and may break with version mismatches,
  # so we don't provide system zstd for this package
  # https://github.com/indygreg/python-zstandard/blob/9eb56949b1764a166845e065542690942a3203d3/c-ext/backend_c.c#L137-L150

  nativeCheckInputs = [
    hypothesis
    pytestCheckHook
  ];

  preCheck = ''
    rm -r zstandard
  '';

  pythonImportsCheck = [ "zstandard" ];

  meta = {
    changelog = "https://github.com/indygreg/python-zstandard/releases/tag/${finalAttrs.src.tag}";
    description = "Zstandard bindings for Python";
    homepage = "https://github.com/indygreg/python-zstandard";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
})
