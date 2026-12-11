{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  hypothesis,
  pytestCheckHook,
  python-dateutil,
  tantivy,
  whoosh,
}:

buildPythonPackage (finalAttrs: {
  pname = "whoosh-compat";
  version = "0.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "stumpylog";
    repo = "whoosh-compat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DmPrNoOGzgTDwHh1GqyTJ7PkXWu2rbWrvNj+8fnjcpE=";
  };

  build-system = [ hatchling ];

  dependencies = [
    python-dateutil
  ];

  optional-dependencies = {
    tantivy = [ tantivy ];
  };

  nativeCheckInputs = [
    hypothesis
    pytestCheckHook
    whoosh
  ]
  ++ finalAttrs.passthru.optional-dependencies.tantivy;

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  disabledTests = [
    # Tests do not account for json subpath support, yet
    "quote-and-backslash-round-trip"
    "test_json_subpath_multitoken_and"
    "test_json_subpath_parse_query_fallback_honors_multitoken_and_or"
    "test_json_subpath_phrase_fallback_slop_is_silently_ignored"
    "test_json_subpath_phrase_fallback_ignores_multitoken"
    "test_json_subpath_phrase_slop_and_multitoken"
  ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pythonImportsCheck = [ "whoosh_compat" ];

  meta = {
    description = "Whoosh query-language parser emitting programmatic tantivy queries";
    homepage = "https://github.com/stumpylog/whoosh-compat/";
    changelog = "https://github.com/stumpylog/whoosh-compat/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
