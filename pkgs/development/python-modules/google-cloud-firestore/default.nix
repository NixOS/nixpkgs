{
  lib,
  aiounittest,
  buildPythonPackage,
  fetchFromGitHub,
  freezegun,
  google-api-core,
  google-auth,
  google-cloud-core,
  google-cloud-testutils,
  grpcio,
  mock,
  proto-plus,
  protobuf,
  pytest-asyncio,
  pytestCheckHook,
  pythonAtLeast,
  pythonOlder,
  pyyaml,
  setuptools,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "google-cloud-firestore";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.34.1";
=======
<<<<<<< HEAD
  version = "2.34.1";
=======
  version = "2.34.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.34.2";
=======
  version = "2.34.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "googleapis";
    repo = "google-cloud-python";
    tag = "google-cloud-firestore-v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3mW9h+eIJbSqhWM/AHeGb+AKK2SH+rNXU/JKDmkXlWc=";
=======
<<<<<<< HEAD
    hash = "sha256-3mW9h+eIJbSqhWM/AHeGb+AKK2SH+rNXU/JKDmkXlWc=";
=======
    hash = "sha256-mfJfy5CVIHdLu9vkim5q6hoLvE/kWJc4CvaC6GCYN9I=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-mfJfy5CVIHdLu9vkim5q6hoLvE/kWJc4CvaC6GCYN9I=";
=======
    hash = "sha256-3mW9h+eIJbSqhWM/AHeGb+AKK2SH+rNXU/JKDmkXlWc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "${finalAttrs.src.name}/packages/google-cloud-firestore";

  build-system = [ setuptools ];

  dependencies = [
    google-api-core
    google-auth
    google-cloud-core
    grpcio
    proto-plus
    protobuf
  ]
  ++ google-api-core.optional-dependencies.grpc;

  pythonRelaxDeps = [ "protobuf" ];

  nativeCheckInputs = [
    freezegun
    google-cloud-testutils
    mock
    pytest-asyncio
    pytestCheckHook
    pyyaml
  ]
  ++ lib.optionals (pythonOlder "3.14") [ aiounittest ];

  preCheck = ''
    # do not shadow imports
    rm -r google
  ''
  + lib.optionalString (pythonAtLeast "3.14") ''
    # aiounittest is not available for Python 3.14
    rm -r tests/unit/v1/test_bulk_writer.py
  '';

  disabledTestPaths = [
    # Tests are broken
    "tests/system/test_system.py"
    "tests/system/test_system_async.py"
    # Test requires credentials
    "tests/system/test_pipeline_acceptance.py"
  ]
  ++ lib.optionals (pythonOlder "3.14") [
    # RuntimeError: There is no current event loop in thread 'MainThread'.
    "tests/unit/v1/test_base_client.py::test_baseclient__emulator_channel"
    "tests/unit/v1/test_bundle.py::TestAsyncBundle::test_async_query"
  ]
  ++ lib.optionals (pythonAtLeast "3.14") [
    # RuntimeError: There is no current event loop in thread 'MainThread'
    # due to eliding aiounittest
    "tests/unit/v1/test_bundle.py::TestAsyncBundle::test_async_query"
  ];

  pythonImportsCheck = [
    "google.cloud.firestore_v1"
    "google.cloud.firestore_admin_v1"
  ];

  passthru = {
    # bulk updater uses wrong tag
    skipBulkUpdate = true;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "google-cloud-firestore-v(.*)"
        "--use-github-releases"
      ];
    };
  };

  meta = {
    description = "Google Cloud Firestore API client library";
    homepage = "https://github.com/googleapis/google-cloud-python/tree/main/packages/google-cloud-firestore";
    changelog = "https://github.com/googleapis/google-cloud-python/tree/${finalAttrs.src.tag}/packages/google-cloud-firestore/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ sarahec ];
  };
})
