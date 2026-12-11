{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  setuptools,

  # dependencies
  argcomplete,
  filelock,
  pandas,
  platformdirs,
  requests,
  tqdm,

  # optional-dependencies
  lxml,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "datacache";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.40.2";
=======
<<<<<<< HEAD
  version = "1.40.2";
=======
  version = "1.42.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.42.3";
=======
  version = "1.40.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "openvax";
    repo = "datacache";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-1WR+Cy/h9O7jqaYxQ9szXfKxMEZtS6L/b0h+mePt62A=";
=======
<<<<<<< HEAD
    hash = "sha256-1WR+Cy/h9O7jqaYxQ9szXfKxMEZtS6L/b0h+mePt62A=";
=======
    hash = "sha256-Hk3N4pM/1cTczvi9ynIs3rZgFHwz0gIwXx8kZOy5Ah4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Hk3N4pM/1cTczvi9ynIs3rZgFHwz0gIwXx8kZOy5Ah4=";
=======
    hash = "sha256-1WR+Cy/h9O7jqaYxQ9szXfKxMEZtS6L/b0h+mePt62A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = [
    setuptools
  ];

  dependencies = [
    argcomplete
    filelock
    pandas
    platformdirs
    requests
    tqdm
  ];

  optional-dependencies = {
    html = [ lxml ];
  };

  pythonImportsCheck = [ "datacache" ];

  nativeCheckInputs = [
    pytestCheckHook
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # Tests spin up a local HTTP server
  __darwinAllowLocalNetworking = true;

  disabledTests = [
    # AttributeError: module 'os' has no attribute 'getuid'
    # (the test removes `os.getuid` and `getpass` falls back on it, as `$USER` is unset in the sandbox)
    "test_users_are_told_apart_without_numeric_ids"
  ];

  meta = {
    description = "Helpers for transparently downloading datasets";
    homepage = "https://github.com/openvax/datacache";
    changelog = "https://github.com/openvax/datacache/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "datacache";
  };
})
