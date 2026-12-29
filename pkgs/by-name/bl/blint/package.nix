{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,

  # tests
  runCommand,
  jq,
  coreutils,
  curl,
  gitMinimal,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "blint";
  version = "4.2.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "owasp-dep-scan";
    repo = "blint";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GRQuX+XOJuEF1kJpJDaCChQnHNGlgwRNG92veITATBc=";
  };

  build-system = [
    python3Packages.poetry-core
  ];

  dependencies = with python3Packages; [
    apkinspector
    appdirs
    appthreat-nyxstone
    apsw
    ar
    custom-json-diff
    defusedxml
    email-validator
    lief
    multi-demangle
    oras
    orjson
    packageurl-python
    # blint >= 4.2.2 requires pyelftools >= 0.33 for DWARF 5 normalization
    # Requires https://github.com/NixOS/nixpkgs/pull/608833
    (pyelftools.overridePythonAttrs (old: {
      version = "0.33";
      src = old.src.override {
        tag = "v0.33";
        hash = "sha256-NqF5A6PRl4uncwNS9j44fIV7ovlljiucvV2Msv0LK/w=";
      };
    }))
    pydantic
    pyyaml
    rich
    symbolic
    wasm-tools
  ];

  pythonRelaxDeps = [
    "apsw"
    "oras"
  ];

  pythonImportsCheck = [
    "blint"
  ];

  nativeCheckInputs =
    with python3Packages;
    [
      pytestCheckHook
      pytest-cov-stub
      writableTmpDirAsHomeHook
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      coreutils
      curl
      gitMinimal
    ];

  postPatch = ''
    # Keep existing PYTHONPATH entries so subprocess tests still find Nixpkgs dependencies:
    # https://github.com/owasp-dep-scan/blint/blob/26cf6e1cf56eeec357404ef543520f0977b69546/tests/test_memsafe_outputs.py#L397
    # https://github.com/owasp-dep-scan/blint/blob/26cf6e1cf56eeec357404ef543520f0977b69546/tests/test_memsafe_outputs.py#L414
    substituteInPlace tests/test_memsafe_outputs.py \
      --replace-fail \
        '"PYTHONPATH": str(REPO)' \
        '"PYTHONPATH": str(REPO) + os.pathsep + env.get("PYTHONPATH", "")'
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # Replace hardcoded macos system paths with packages from nixpkgs so tests work inside the sandbox
    # (libgmalloc.dylib is only used as a sample Mach-O dylib on disk, so any other dylib works)
    substituteInPlace tests/test_binary.py \
      --replace-fail '"/bin/ls"' '"${lib.getExe' coreutils "ls"}"' \
      --replace-fail '"/usr/lib/libgmalloc.dylib"' '"${lib.getLib curl}/lib/libcurl.dylib"' \
      --replace-fail '"/usr/bin/curl"' '"${lib.getExe curl}"'
    substituteInPlace tests/test_binary.py tests/test_cache.py tests/test_determinism.py \
      --replace-fail '"/usr/bin/git"' '"${lib.getExe gitMinimal}"'
    # Keep existing PYTHONPATH entries so subprocess tests still find Nixpkgs dependencies
    # https://github.com/owasp-dep-scan/blint/blob/26cf6e1cf56eeec357404ef543520f0977b69546/tests/test_determinism.py#L275
    substituteInPlace tests/test_determinism.py \
      --replace-fail \
        'env={**os.environ, "PYTHONPATH": str(REPO_ROOT)},' \
        'env={**os.environ, "PYTHONPATH": str(REPO_ROOT) + os.pathsep + os.environ.get("PYTHONPATH", "")},'
  '';

  disabledTests = [
    # only runs on windows and fails, obviously
    "test_demangle"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Needs Apple system files or tools not available in the sandbox
    # (/System/Library, dyld_info, xcrun, codesign)
    "test_real_airplay_driver_is_a_platform_binary_system_plugin"
    "test_index_confirms_the_binds_dyld_reports_for_a_real_binary"

    # The test expects Apple's `strip`, whereas in Nixpkgs it's `llvm-strip`,
    # so the results differ and it fails
    "test_universal_binary_attributes_properties_per_slice"
  ];

  passthru.tests =
    runCommand "blint-test"
      {
        nativeBuildInputs = [
          finalAttrs.finalPackage
          writableTmpDirAsHomeHook
          jq
        ];
      }
      ''
        blint -i ${lib.getExe finalAttrs.finalPackage} -o blint
        jq . blint/*.json | tee $out
      '';

  meta = {
    description = "Binary Linter to check the security properties, and capabilities in executables";
    homepage = "https://github.com/owasp-dep-scan/blint";
    changelog = "https://github.com/owasp-dep-scan/blint/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ ethancedwards8 ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "blint";
  };
})
