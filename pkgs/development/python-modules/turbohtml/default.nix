{
  buildPythonPackage,
  coverage,
  docutils,
  fetchFromGitHub,
  httpx2,
  jinja2,
  lib,
  meson,
  meson-python,
  ninja,
  pyperf,
  pyprojectVersionPatchHook,
  pytest-codspeed,
  pytest-mock,
  pytestCheckHook,
  python-sbom,
  python-sbom-backend,
  tenacity,
  tinycss2,
}:

let
  html5lib-tests = fetchFromGitHub {
    owner = "html5lib";
    repo = "html5lib-tests";
    rev = "9fb614afaa42ce8787840f057b32084308e76549";
    hash = "sha256-I9Sp8wCO0oXRzdmIsR889fSlzM8GXUoDc7tFUuDBmKk=";
  };
in
buildPythonPackage (finalAttrs: {
  pname = "turbohtml";
  version = "1.19.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tox-dev";
    repo = "turbohtml";
    tag = finalAttrs.version;
    hash = "sha256-6CHy9n2PLH8IMcIZsSQcV3bqOCbLBBneylmTYSysISQ=";
  };

  postPatch = ''
    rmdir tests/html5lib-tests
    ln -s ${html5lib-tests} tests/html5lib-tests

    patchShebangs tools
  '';

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  pythonRemoveBuildSystem = [
    "patchelf"
  ];

  build-system = [
    meson
    meson-python
    ninja
    python-sbom
    python-sbom-backend
  ];

  pythonImportsCheck = [ "turbohtml" ];

  nativeCheckInputs = [
    coverage # imported in tests/test_fuzz_round_trip_cli.py
    docutils
    httpx2
    jinja2
    pyperf
    pytest-codspeed
    pytest-mock
    pytestCheckHook
    tenacity
    tinycss2
  ];

  disabledTestPaths = [
    # tests modify $PYTHONPATH
    "tests/test_fuzz_release_diff.py"
    # we cannot generate the version from git
    "tests/build/test_generate_version.py"
    # tests depend on submodules
    "tests/_html/url/test_idna.py"
    "tests/conformance"
    "tests/url/test_idna.py"
    # tests depend on insecure html5lib
    "tests/query/test_xslt.py"
    "tests/test_fuzz_html5lib_reference.py"
    "tests/test_fuzz_html5lib_templates.py"
    "tests/test_fuzz_js_names_reader.py"
    "tests/test_fuzz_round_trip_checks.py"
    "tests/test_fuzz_round_trip_cli.py"
    "tests/test_fuzz_sanitize_oracles.py"
    "tests/test_fuzz_sanitize_oracles_cli.py"
    "tests/test_fuzz_target_edges.py"
  ];

  disabledTests = [
    # tests expect turbohtml to be imported from src
    "test_reachability_cli"
    "test_reachability_matches_path_suffix_only"
    "test_reachability_target_functions_follow_registry"
    "test_reachability_unreached_names_zero_coverage"
    "test_reachability_uses_public_function_source"
  ];

  meta = {
    changelog = "https://github.com/tox-dev/turbohtml/blob/${finalAttrs.src.tag}/docs/changelog.rst";
    description = "Fast, fully typed HTML toolkit for Python, powered by a C-accelerated core";
    homepage = "https://github.com/tox-dev/turbohtml";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
