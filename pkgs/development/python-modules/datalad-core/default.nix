{
  lib,
  buildPythonPackage,
  fetchgit,

  # nativeBuildInputs
  gitMinimal,

  # build-system
  hatch-vcs,
  hatchling,

  # dependencies
  datalad,
  datasalad,
  looseversion,
  more-itertools,

  # optional-dependencies
  git-annex,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "datalad-core";
  version = "0.3.0-unstable-2026-07-20";
  pyproject = true;

  src = fetchgit {
    url = "https://hub.datalad.org/datalad/datalad-core.git";
    # no v0.3.0 tag
    rev = "4b316b571b2ed6a0e6c4fd4f818170f37786b2f7";
    hash = "sha256-+87pMoHFv1630jwumTQ9FcERNpXlOmGSyFvgau1EblI=";
  };

  env.SETUPTOOLS_SCM_PRETEND_VERSION = "0.3.0";

  nativeBuildInputs = [
    gitMinimal
  ];

  build-system = [
    hatch-vcs
    hatchling
  ];

  dependencies = [
    datalad
    datasalad
    looseversion
    more-itertools
  ];

  optional-dependencies = {
    annex = [ git-annex ];
  };

  disabledTests = [
    "test_call_annex_json_lines"
    "test_call_git_oneline"
  ];

  nativeCheckInputs = [
    datasalad
    git-annex
    pytestCheckHook
  ]
  ++ finalAttrs.passthru.optional-dependencies.annex;

  pythonImportsCheck = [ "datalad_core" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Core library for the datalad-framework";
    homepage = "https://www.datalad.org";
    changelog = "https://hub.datalad.org/datalad/datalad-core/src/branch/main/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      gador
    ];
  };
})
