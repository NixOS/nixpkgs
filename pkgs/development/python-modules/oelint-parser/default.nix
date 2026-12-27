{
  lib,
  fetchFromGitHub,
  fetchpatch,
  buildPythonPackage,
  setuptools,
  deprecated,
  regex,
  pytest-cov-stub,
  pytest-forked,
  pytest-random-order,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "oelint-parser";
  version = "8.14.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "priv-kweihmann";
    repo = "oelint-parser";
    tag = finalAttrs.version;
    hash = "sha256-mHugzD6BphL+Sav9vDZLxDATZKGRH0WlqGNGYSAeb40=";
  };

  pythonRelaxDeps = [
    "deprecated"
    "regex"
  ];

  build-system = [ setuptools ];

  dependencies = [
    regex
    deprecated
  ];

  nativeCheckInputs = [
    pytest-cov-stub
    (pytest-forked.overridePythonAttrs (old: {
      patches = old.patches or [ ] ++ [
        # https://github.com/pytest-dev/pytest-forked/pull/112
        (fetchpatch {
          url = "https://github.com/pytest-dev/pytest-forked/commit/011c39af6f9adc26ef2881d97b2df7bc77f3ab7d.patch";
          hash = "sha256-gqGctTRRjLfivVpU4jJ4TessvHAXb6Mw58TeFLe+y24=";
        })
      ];
    }))
    pytest-random-order
    pytestCheckHook
  ];

  pythonImportsCheck = [ "oelint_parser" ];

  meta = {
    description = "Alternative parser for bitbake recipes";
    homepage = "https://github.com/priv-kweihmann/oelint-parser";
    changelog = "https://github.com/priv-kweihmann/oelint-parser/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ otavio ];
  };
})
