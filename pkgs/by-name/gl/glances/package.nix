{
  lib,
  stdenv,
  fetchFromGitHub,
  hddtemp,
  nixosTests,
  podman,
  python3Packages,
  which,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "glances";
  version = "5.0.0.1";
  pyproject = true;

  disabled = python3Packages.isPyPy || python3Packages.pythonOlder "3.11";

  src = fetchFromGitHub {
    owner = "nicolargo";
    repo = "glances";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QmfOwV5IQzHPTbb6RsbNfuYEBVxflxZ0XccTwJ8U9Rs=";
  };

  build-system = with python3Packages; [ setuptools ];

  nativeBuildInputs = [
    python3Packages.pyprojectVersionPatchHook
  ];

  # On Darwin this package segfaults due to mismatch of pure and impure
  # CoreFoundation. This issues was solved for binaries but for interpreted
  # scripts a workaround below is still required.
  # Relevant: https://github.com/NixOS/nixpkgs/issues/24693
  makeWrapperArgs = lib.optionals stdenv.hostPlatform.isDarwin [
    "--set"
    "DYLD_FRAMEWORK_PATH"
    "/System/Library/Frameworks"
  ];

  # some tests fail in darwin sandbox
  doCheck = !stdenv.hostPlatform.isDarwin;

  dependencies =
    with python3Packages;
    [
      fastapi
      jinja2
      msgpack
      prometheus-client
      psutil
      pyjwt
      requests
      shtab
      uvicorn
    ]
    ++ [ which ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ hddtemp ];

  passthru.tests = {
    service = nixosTests.glances;
  };

  nativeCheckInputs =
    with python3Packages;
    [
      chevron
      httpx2
      pysmart
      pytest-asyncio
      pytestCheckHook
    ]
    ++ [
      podman
      which
    ];

  # writable $XDG_CACHE_HOME in sandbox
  preCheck = ''
    export XDG_CACHE_HOME=$NIX_BUILD_TOP/xdg-cache
    mkdir -p "$XDG_CACHE_HOME"
  '';

  disabledTestPaths = [
    # Requires a real browser via Playwright (skipped upstream when not
    # installed, but disable explicitly to avoid depending on that)
    "tests/test_webui_browser.py"
  ];

  disabledTests = [
    # Spawns a `python -I` subprocess; isolated mode ignores PYTHONPATH, so
    # the Nix site-packages (e.g. psutil) are not visible to it
    "test_importing_glances_leaves_sys_path_alone"
    # Spawns a subprocess with PYTHONPATH set to the repo root only, hiding
    # the Nix site-packages ("psutil library not found")
    "test_quitting_does_not_wait_for_the_llm_call"
    # Upstream pipe handling currently fails under the new 4.5.2 sanitization coverage
    "test_pipe"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    "test_a_collection_view_is_keyed_by_primary_key"
    "test_a_v4_template_fails_with_a_hint"
    "test_background_reads_do_not_update"
    "test_bits_is_the_tui_network_unit"
    "test_build_process_list_skips_only_the_process_raising_system_error"
    "test_disable_config_exec_holds_under_issue_and_fetch"
    "test_every_real_plugin_answers_through_rest"
    "test_phys_core_returns_int"
    "test_processlist_is_not_narrowed_by_the_export_filter"
    "test_the_default_template_is_v4s_layout"
    "test_the_first_read_has_rates"
    "test_the_notebook_runs"
  ];

  meta = {
    homepage = "https://nicolargo.github.io/glances/";
    description = "Cross-platform curses-based monitoring tool";
    mainProgram = "glances";
    changelog = "https://github.com/nicolargo/glances/blob/${finalAttrs.src.tag}/NEWS.rst";
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [
      koral
      miniharinn
    ];
  };
})
