{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  pytestCheckHook,
  blessed,
  codefind,
  ovld,
  watchdog,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "jurigged";
  version = "0.6.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "breuleux";
    repo = "jurigged";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Gf3BDs+i3/xxGwTTD42nqSxPU4ztC+reW+IjoNLiZRc=";
  };

  build-system = [ hatchling ];

  dependencies = [
    blessed
    codefind
    ovld
    watchdog
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  # These tests are non-deterministically flaky under the build sandbox; the
  # failing set observed is test_prerun, test_postrun and test_prerun_postrun.
  # One rewrite is delivered twice as an inotify modified event, which
  # upstream's mtime dedupe (src/jurigged/live.py:134) does not eliminate in
  # the sandbox, so the prerun/postrun hooks fire twice and the exact counts
  # asserted by these tests do not match. The remaining 175 tests still run and
  # pass.
  disabledTests = [
    "test_prerun"
    "test_postrun"
    "test_prerun_postrun"
  ];

  pythonImportsCheck = [ "jurigged" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Live update of Python functions";
    homepage = "https://github.com/breuleux/jurigged";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.fluffy-den ];
    mainProgram = "jurigged";
  };
})
