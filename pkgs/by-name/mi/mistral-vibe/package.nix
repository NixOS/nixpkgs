{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  callPackage,
  rustPlatform,

  # tests
  gitMinimal,
  uv,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mistral-vibe";
  version = "3.2.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mistralai";
    repo = "mistral-vibe";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LywRbrxjLfwGMMlkB4DF3PfGydkE70CRMIvLgx7l6JA=";
  };

  patches = [
    # os.nice() fails with EPERM in the sandbox
    ./tolerate-unavailable-nice.patch

    # OTLP exporters before 1.45 have no `_transport` parameter
    ./support-legacy-otlp-exporter.patch

    # ACP 1.2: token usage notifications, explicit nulls, and quota/status
    ./support-acp-1.2.patch
  ];

  postPatch =
    # The e2e tests expect the `vibe` executables to sit next to the Python interpreter
    ''
      substituteInPlace tests/e2e/common.py \
        --replace-fail \
          'Path(sys.executable).with_name(' \
          "Path('$out/bin/vibe').with_name("
    ''
    # The MCP client sanitizes the server environment, dropping the Nix test dependencies.
    + ''
      substituteInPlace tests/tools/test_mcp.py \
        --replace-fail \
          'build_stdio_params([sys.executable, str(script)])' \
          'build_stdio_params([sys.executable, str(script)], env={"PYTHONPATH": ":".join(sys.path)})'
    '';

  # The Unified Harness native extension (`mistralai_vibe_local_harness._native`)
  cargoRoot = "harness/core";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    sourceRoot = "${finalAttrs.src.name}/${finalAttrs.cargoRoot}";
    hash = "sha256-PTvVfzxqYphQGE1dR0BhM/D0MvM3oSL1u5s+Q1fxmAE=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  env = {
    # The v8 crate would otherwise download these at build time
    RUSTY_V8_ARCHIVE = finalAttrs.passthru.librusty_v8.archive;
    RUSTY_V8_SRC_BINDING_PATH = finalAttrs.passthru.librusty_v8.srcBinding;
  };

  # Replicate what upstream's custom build backend (build_backend/maturin_backend.py)
  # does before handing over to maturin, without its zig/manylinux portability
  # tweaks and with the Rust TUI built separately.
  preBuild = ''
    mkdir -p .native-build
    cp -r harness/core .native-build/harness-core
    cp -r harness/runtimes/python/python/mistralai_vibe_local_harness .

    mkdir -p vibe/_bin
    cp ${lib.getExe finalAttrs.passthru.vibe-rs} vibe/_bin/vibe-rs
  '';

  # Preserve the dlopen() dependencies that the outer fixup strips from vibe-rs
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath "${lib.makeLibraryPath finalAttrs.passthru.vibe-rs.runtimeDependencies}" "$out/${python3Packages.python.sitePackages}/vibe/_bin/vibe-rs"
  '';

  pythonRelaxDeps = true;
  pythonRemoveDeps = [
    # Not packaged in nixpkgs, and not imported by vibe
    "opentelemetry-exporter-otlp-common"
  ];
  dependencies =
    with python3Packages;
    [
      agent-client-protocol
      annotated-types
      anyio
      attrs
      authlib
      beautifulsoup4
      brotli
      cachetools
      certifi
      cffi
      charset-normalizer
      click
      croniter
      cryptography
      eval-type-backport
      filelock
      gitdb
      gitpython
      giturlparse
      google-auth
      googleapis-common-protos
      h11
      httpcore
      httpcore2
      httpx
      httpx2
      humanize
      idna
      jaraco-classes
      jaraco-context
      jaraco-functools
      joserfc
      jsonpatch
      jsonpath-python
      jsonpointer
      jsonschema
      jsonschema-specifications
      keyring
      markdownify
      mcp
      mcp-types
      miniaudio
      mistralai
      mistralai-otel-observability
      mistralai-vibe-harness
      more-itertools
      opentelemetry-api
      opentelemetry-exporter-http-transport
      opentelemetry-exporter-otlp-proto-common
      opentelemetry-exporter-otlp-proto-http
      opentelemetry-proto
      opentelemetry-sdk
      opentelemetry-semantic-conventions
      packaging
      pexpect
      protobuf
      ptyprocess
      pyasn1
      pyasn1-modules
      pycparser
      pydantic
      pydantic-core
      pydantic-settings
      pyjwt
      python-dateutil
      python-dotenv
      python-multipart
      pyyaml
      referencing
      requests
      rfc8785
      rpds-py
      sentry-sdk
      setproctitle
      six
      smmap
      socksio
      soupsieve
      sse-starlette
      starlette
      structlog
      tenacity
      tomlkit
      tree-sitter
      tree-sitter-bash
      truststore
      typing-extensions
      typing-inspection
      urllib3
      uuid-utils
      uvicorn
      watchfiles
      websockets
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      jeepney
      secretstorage
    ];

  pythonImportsCheck = [ "vibe" ];

  nativeCheckInputs = [
    # vibe.core.agent_loop.TeleportError: Teleport requires git to be installed.
    gitMinimal
    python3Packages.pyte
    python3Packages.pytest-asyncio
    python3Packages.pytest-xdist
    python3Packages.pytestCheckHook
    python3Packages.respx
    python3Packages.rich
    python3Packages.tomli-w
    uv
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  # Make sure that the installed runtime, which ships the native extension, is imported
  preCheck = ''
    rm -rf mistralai_vibe_local_harness
  ''
  # Vibe logs an extra "Loaded custom SSL certificates" warning that the OIDC tests do not expect
  + ''
    unset SSL_CERT_FILE
  '';

  disabledTests = [
    # Both Sentry's asyncio integration and the ACP handler capture the same exception.
    "test_acp_session_counts_a_failed_request"

    # Python 3.14's Path.resolve() no longer raises on symlink loops
    "test_file_effect_inside_a_symlink_loop_has_no_location"

    # Directory permission checks are ineffective in the Nix sandbox
    "test_has_keyring_backend_handles_real_unreadable_and_malformed_keyringrc"

    # TypeError: cannot pickle 'itertools.count' object (Python 3.14 compatibility)
    "test_orchestrator_deepcopies_and_stays_functional"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # The killed shell's stdout does not close in time (TimeoutError)
    "test_killing_a_shell_right_after_its_first_output_kills_its_next_command"

    # The macOS trust store rejects the tests' self-signed CAs in the sandbox
    # ssl.SSLCertVerificationError: ('OSStatus -26276',)
    "test_a_trusted_intermediate_anchors_the_server_chain"
    "test_handshakes_verify_with_cached_anchors"
    "test_oidc_full_flow_routes_through_https_proxy_with_custom_ca"
    "test_the_configured_client_certificate_passes_a_server_that_requires_one"
  ];

  disabledTestPaths = [
    # The app-server suite makes up ~96% of the test time, and many of its tests hang
    # retrying model calls to the (unreachable) Mistral API in the sandbox
    "tests/app_server"

    # These tests invoke uv run and fail to import the packaged pydantic extension.
    "tests/e2e/agent_loop_characterization/test_resume.py"
    "tests/e2e/agent_loop_characterization/test_subagents.py"
    "tests/e2e/agent_loop_characterization/test_tool_execution.py"
    "tests/e2e/agent_loop_characterization/test_tool_permissions.py"
    "tests/e2e/agent_loop_characterization/test_user_interaction.py"
    "tests/e2e/test_cli_tui_hooks.py"
    "tests/e2e/test_cli_tui_onboarding.py"
    "tests/e2e/test_cli_tui_session_exit.py"
    "tests/e2e/test_cli_tui_streaming.py"
    "tests/e2e/test_cli_tui_target_bash_interrupt.py"
    "tests/e2e/test_cli_tui_tool_approval.py"

    # Network-dependent tests
    "tests/acp/test_acp_entrypoint_smoke.py"
    "tests/e2e/test_programmatic_resume_released_session.py"

    # The installer is run with a PATH restricted to /usr/bin:/bin, where the
    # sandbox provides no `bash`
    "tests/test_install_script.py"

    # Perf tooling: needs `ps` and the unpackaged mistralai-vibe-harness
    "tests/scripts/perf"

    # Release and build tooling, irrelevant for us
    # ModuleNotFoundError: No module named 'maturin'
    "tests/test_maturin_backend.py"
    "tests/test_release_wheel_tags.py"
    "tests/test_setup_linux_pyinstaller_build.py"
  ];

  __darwinAllowLocalNetworking = true;

  passthru = {
    inherit (python3Packages.mistralai-vibe-harness) librusty_v8;
    vibe-rs = callPackage ./vibe-rs.nix {
      inherit (finalAttrs) version src meta;
    };
  };

  meta = {
    description = "Minimal CLI coding agent by Mistral";
    homepage = "https://github.com/mistralai/mistral-vibe";
    changelog = "https://github.com/mistralai/mistral-vibe/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
      shikanime
      mana-byte
    ];
    mainProgram = "vibe";
  };
})
