{
  lib,
  buildPythonPackage,
  fetchPypi,
  writableTmpDirAsHomeHook,
  bash,
  git,

  # build-system
  hatchling,

  # dependencies
  chromadb,
  huggingface-hub,
  numpy,
  python-dateutil,
  pyyaml,
  tokenizers,

  # tests
  hypothesis,
  pillow,
  psutil,
  pytest-xdist,
  pytestCheckHook,
  scipy,
}:

buildPythonPackage rec {
  pname = "mempalace";
  version = "3.12.0";
  pyproject = true;
  __structuredAttrs = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-9UzTHQUPyMdrqCK8ML6TWA7LuDinpQozXZoRkr0n0zU=";
  };

  build-system = [ hatchling ];

  dependencies = [
    chromadb
    huggingface-hub
    numpy
    python-dateutil
    pyyaml
    tokenizers
  ];

  pythonImportsCheck = [ "mempalace" ];

  preCheck = ''
    # mempalace drops every PYTHONPATH entry from sys.path on import, which
    # removes all dependencies from the test environment. The tests import the
    # source tree (pythonpath = ["."]), so patching it does not alter the
    # installed package.
    substituteInPlace mempalace/__init__.py \
      --replace-fail 'leaked = os.environ.get("PYTHONPATH", None)' 'leaked = None'
  '';

  nativeCheckInputs = [
    bash
    git
    hypothesis
    pillow
    psutil
    pytest-xdist
    pytestCheckHook
    scipy
    writableTmpDirAsHomeHook
  ];

  disabledTests = [
    # Require network access to download the embedding model
    "test_an_interrupted_move_keeps_the_closet_copy_until_the_aaak_copy_is_stored"
    "test_a_failed_write_keeps_the_previous_entries"
    "test_minilm_embeds_a_bare_string_as_one_vector"
  ];

  disabledTestPaths = [
    # Needs the coverage module and is only relevant to upstream's CI
    "tests/test_coverage_gate.py"
    # Timing budget, flaky in the build sandbox
    "tests/benchmarks/test_performance_budgets.py"

    # Spawn python in isolated mode or with a scrubbed environment, which
    # drops the PYTHONPATH that provides every dependency in the Nix build
    "tests/mcp/test_protocol.py"
    "tests/mcp/test_stale_library.py"
    "tests/test_antigravity_hooks_shell.py"
    "tests/test_cli.py"
    "tests/test_closet_llm.py"
    "tests/test_embeddinggemma2_chroma_warning.py"
    "tests/test_hook_resolver.py"
    "tests/test_hooks_bash_compat.py"
    "tests/test_hooks_shell.py"
    "tests/test_init.py"
    "tests/test_kg_path.py"
    "tests/test_mcp_light_server.py"
    "tests/test_mcp_server_eof.py"
    "tests/test_mcp_server_package.py"
    "tests/test_mcp_stdio_protection.py"
    "tests/test_mine_hub_include_ignored.py"
    "tests/test_mine_hub_include_subagents.py"
    "tests/test_non_regular_file_guards.py"
    "tests/test_proc_safe_child.py"
    "tests/test_repair_encoding_cli.py"
    "tests/test_revision_write_failures.py"
    "tests/test_rooms_journal_members.py"
    "tests/test_rooms_pending_snapshot_contract.py"
    "tests/test_serve.py"
    "tests/test_sqlite_exact_backend.py"
    "tests/test_wing_split_plan_pin.py"
  ];

  meta = with lib; {
    description = "Give your AI a memory — mine projects and conversations into a searchable palace";
    homepage = "https://github.com/MemPalace/mempalace";
    license = licenses.mit;
    mainProgram = "mempalace";
    maintainers = with lib.maintainers; [ paulfariello ];
  };
}
