{
  lib,
  buildHomeAssistantComponent,
  cronsim,
  fetchFromGitHub,
  fetchNpmDeps,
  fonttools,
  home-assistant,
  nodejs,
  npmHooks,
  pytest-cov-stub,
  pytest-freezer,
  pytest-homeassistant,
  pytestCheckHook,
  skia-pathops,
}:
buildHomeAssistantComponent (finalAttrs: {
  owner = "frenck";
  domain = "spook";
  version = "6.1.0";

  src = fetchFromGitHub {
    inherit (finalAttrs) owner;
    repo = finalAttrs.domain;
    tag = "v${finalAttrs.version}";
    hash = "sha256-BEJclB9VQDHIgWC/znotrqccVv8O28UeEP1G4UL4iVE=";
  };

  patches = [
    ./remove-sub-integration-symlink-hack.patch
  ];

  postPatch = ''
    substituteInPlace custom_components/spook/manifest.json \
      --replace-fail '"version": "0.0.0"' '"version": "${finalAttrs.version}"'
  '';

  npmDeps = fetchNpmDeps {
    src = "${finalAttrs.src}/frontend";
    name = "spook-${finalAttrs.version}-npm-deps";
    hash = "sha256-9wrESqzOXfUJsEzXPQa7ag69MBcwO6WrBc7Lucr+s3Y=";
  };

  npmRoot = "frontend";

  nativeBuildInputs = [
    nodejs
    npmHooks.npmConfigHook
    npmHooks.npmBuildHook
  ];

  preBuild = ''
    cd frontend
  '';

  npmBuildScript = "build:release";

  postBuild = ''
    cd ..
  '';

  dependencies = [
    cronsim
    skia-pathops
  ];

  postInstall = ''
    mkdir -p $out/design/icons
    cp -r design/icons/keywords $out/design/icons/
  '';

  nativeCheckInputs = [
    fonttools
    home-assistant
    pytest-cov-stub
    pytest-freezer
    pytest-homeassistant
    pytestCheckHook
  ]
  ++ lib.concatMap (component: home-assistant.getPackages component home-assistant.python3Packages) [
    "default_config"
    "dhcp"
    "homekit"
    "hue"
    "matter"
    "mobile_app"
    "ssdp"
    "thread"
    "usb"
    "zha"
    "zwave_js"
  ];

  disabledTests = [
    # tests check the exact library version
    "_is_the_one_home_assistant_runs"
  ];

  disabledTestPaths = [
    # trying to write broken filename
    "tests/icons/test_local_icons.py::test_a_name_that_is_not_utf8_can_be_stored"
    # re-execs breaking PYTHONPATH
    "tests/test_reader_differential.py"
    # The sub-integration symlink hack is patched out by us
    "tests/test_setup.py::test_remove_entry_unlinks_sub_integrations"
    "tests/test_setup.py::test_setup_entry_loads_freshly_linked_sub_integration"
    "tests/test_setup.py::test_setup_entry_restarts_for_helpers_left_without_their_link"
    # requires git
    "tests/test_layout.py::test_nothing_names_a_moved_module_by_its_old_name"
    # RuntimeError: Event loop is closed
    "tests/ui_helpers/test_writing_people_and_tags.py"
    "tests/usage/test_finding_core_references.py::test_one_unreadable_does_not_stop_the_round"
    # timing sensitive
    "tests/xray/test_model_benchmark.py"
  ];

  meta = {
    changelog = "https://github.com/frenck/spook/releases/tag/${finalAttrs.src.tag}";
    description = "Toolbox for Home Assistant";
    homepage = "https://spook.boo/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kkoniuszy ];
  };
})
