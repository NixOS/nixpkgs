{
  lib,
  buildPythonPackage,
  coverage,
  fetchFromGitHub,
  hatchling,
  lifx-emulator-core,
  pytest-asyncio,
  pytest-benchmark,
  pytest-cov-stub,
  pytest-retry,
  pytest-timeout,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "lifx-async";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "8.1.3";
=======
<<<<<<< HEAD
  version = "8.1.3";
=======
  version = "8.1.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "8.1.4";
=======
  version = "8.1.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Djelibeybi";
    repo = "lifx-async";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-5S+NeACieMwL5Pm6e86gGJjFM5hqcGMiye4jZPLxdbs=";
=======
<<<<<<< HEAD
    hash = "sha256-5S+NeACieMwL5Pm6e86gGJjFM5hqcGMiye4jZPLxdbs=";
=======
    hash = "sha256-ZbaSVqPs8c7UOsiYy6iuZbTjLrh5L5cSP2/09McNmds=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ZbaSVqPs8c7UOsiYy6iuZbTjLrh5L5cSP2/09McNmds=";
=======
    hash = "sha256-5S+NeACieMwL5Pm6e86gGJjFM5hqcGMiye4jZPLxdbs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [ hatchling ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    coverage # undocumented, indirect dependency of pytest-cov
    lifx-emulator-core
    pytest-asyncio
    pytest-benchmark
    pytest-cov-stub
    pytest-retry
    pytest-timeout
    pytestCheckHook
  ];

  disabledTestPaths = [
    # those tests require ruff formatter
    "tests/test_products/test_product_generator.py::TestFormatGeneratedFiles::test_formats_generated_file_in_place"
    "tests/test_protocol/test_protocol_generator.py::TestFormatGeneratedFiles::test_formats_generated_file_in_place"
    "tests/test_theme/test_theme_generator.py::TestMainAtomicWrite::test_success_replaces_target_and_leaves_no_stray_file"
    "tests/test_theme/test_theme_generator.py::TestMainAtomicWrite::test_generated_module_is_world_readable_under_any_umask"
  ];

  pythonImportsCheck = [ "lifx" ];

  meta = {
    description = "Modern, type-safe, async Python library for controlling LIFX lights";
    homepage = "https://github.com/Djelibeybi/lifx-async/";
    license = lib.licenses.upl;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
