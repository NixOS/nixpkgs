{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pydantic,
  pytest-asyncio,
  pytestCheckHook,
  pyyaml,
  stdenv,
  writableTmpDirAsHomeHook,
  zeroconf,
}:

buildPythonPackage (finalAttrs: {
  pname = "lifx-emulator-core";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.15.2";
=======
<<<<<<< HEAD
  version = "3.15.2";
=======
  version = "3.15.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.15.3";
=======
  version = "3.15.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Djelibeybi";
    repo = "lifx-emulator";
    tag = "core-v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-tmBFtsfK0nwFkogvylyHSAyROp88E3MokMdUwWhBhZ4=";
=======
<<<<<<< HEAD
    hash = "sha256-tmBFtsfK0nwFkogvylyHSAyROp88E3MokMdUwWhBhZ4=";
=======
    hash = "sha256-29vuoc1fh+NAdeBdpi9JDYASsKJQzZtcCan48O0WQtk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-29vuoc1fh+NAdeBdpi9JDYASsKJQzZtcCan48O0WQtk=";
=======
    hash = "sha256-tmBFtsfK0nwFkogvylyHSAyROp88E3MokMdUwWhBhZ4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "${finalAttrs.src.name}/packages/lifx-emulator-core";

  build-system = [ hatchling ];

  dependencies = [
    pydantic
    pyyaml
    zeroconf
  ];

  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  disabledTestPaths = lib.optionals stdenv.hostPlatform.isDarwin [
    # mdns is not supported in Darwin build sandbox
    "tests/test_mdns_config.py::test_mdns_mixed_records"
    "tests/test_mdns_lifecycle.py::test_membership_add_remove_readd_wire"
    "tests/test_mdns_responder.py::test_default_record_sets"
    "tests/test_mdns_responder.py::test_tracer_legacy_unicast"
    "tests/test_mdns_review.py::test_readd_after_wire_ttl_with_delayed_self_cached_ptr"
  ];

  pythonImportsCheck = [ "lifx_emulator" ];

  meta = {
    description = "Core Python library for emulating LIFX devices using the LAN protocol";
    homepage = "https://github.com/Djelibeybi/lifx-emulator/tree/main/packages/lifx-emulator-core";
    license = lib.licenses.upl;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
