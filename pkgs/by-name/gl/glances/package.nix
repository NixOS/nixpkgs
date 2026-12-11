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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "4.5.9";
  pyproject = true;

  disabled = python3Packages.isPyPy;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "5.0.0.1";
  pyproject = true;

  disabled = python3Packages.isPyPy || python3Packages.pythonOlder "3.11";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "4.5.9";
  pyproject = true;

  disabled = python3Packages.isPyPy;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "nicolargo";
    repo = "glances";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-CvT9GQ29xXTVxC7V2nGmfDhHLsAtF61+XMMLG8cmHww=";
=======
<<<<<<< HEAD
    hash = "sha256-CvT9GQ29xXTVxC7V2nGmfDhHLsAtF61+XMMLG8cmHww=";
=======
    hash = "sha256-QmfOwV5IQzHPTbb6RsbNfuYEBVxflxZ0XccTwJ8U9Rs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-QmfOwV5IQzHPTbb6RsbNfuYEBVxflxZ0XccTwJ8U9Rs=";
=======
    hash = "sha256-CvT9GQ29xXTVxC7V2nGmfDhHLsAtF61+XMMLG8cmHww=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  build-system = with python3Packages; [ setuptools ];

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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      defusedxml
      packaging
      psutil
      pyinstrument
      pysnmp
      fastapi
      uvicorn
      requests
      jinja2
      pyjwt
      prometheus-client
      shtab
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      fastapi
      jinja2
      msgpack
      prometheus-client
      psutil
      pyjwt
      requests
      shtab
      uvicorn
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      defusedxml
      packaging
      psutil
      pyinstrument
      pysnmp
      fastapi
      uvicorn
      requests
      jinja2
      pyjwt
      prometheus-client
      shtab
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
      pysmart
      pytestCheckHook
      selenium
=======
<<<<<<< HEAD
<<<<<<< HEAD
      pysmart
      pytestCheckHook
      selenium
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      httpx2
      pysmart
      pytest-asyncio
      pytestCheckHook
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      pysmart
      pytestCheckHook
      selenium
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    ]
    ++ [
      podman
      which
    ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  disabledTestPaths = [
    # Message: Unable to obtain driver for chrome
    "tests/test_webui.py"
  ];

  disabledTests = [
    # Upstream bug: diskio plugin doesn't check if args is None before accessing attributes
    # Bug report: https://github.com/nicolargo/glances/issues/3429
    "test_msg_curse_returns_list"
    "test_msg_curse_with_max_width"
    # Network test expects visible network interfaces
    # Default config hides loopback and interfaces without IP (glances.conf)
    # In Nix sandbox environment, this results in zero visible interfaces
    "test_glances_api_plugin_network"
    # Test always returns 3 plugin updates, but needs >=5 to not fail
    # May be an upstream bug, see: https://github.com/nicolargo/glances/issues/3430
    "test_perf_update"
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  disabledTestPaths = [
    # Message: Unable to obtain driver for chrome
    "tests/test_webui.py"
  ];

  disabledTests = [
    # Upstream bug: diskio plugin doesn't check if args is None before accessing attributes
    # Bug report: https://github.com/nicolargo/glances/issues/3429
    "test_msg_curse_returns_list"
    "test_msg_curse_with_max_width"
    # Network test expects visible network interfaces
    # Default config hides loopback and interfaces without IP (glances.conf)
    # In Nix sandbox environment, this results in zero visible interfaces
    "test_glances_api_plugin_network"
    # Test always returns 3 plugin updates, but needs >=5 to not fail
    # May be an upstream bug, see: https://github.com/nicolargo/glances/issues/3430
    "test_perf_update"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Upstream pipe handling currently fails under the new 4.5.2 sanitization coverage
    "test_pipe"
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
