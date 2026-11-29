{
  lib,
  buildPythonPackage,
  entroly-core,
  fetchFromGitHub,
  gitMinimal,
  hatchling,
  httpx,
  mcp_1,
  nix-update-script,
  pytestCheckHook,
  pyyaml,
  starlette,
  testers,
  truststore,
  uvicorn,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "entroly";
  version = "1.0.93";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "juyterman1000";
    repo = "entroly";
    tag = "entroly-v${finalAttrs.version}";
    hash = "sha256-T5hYoVW/h8kkJCfZPhNnoA4r23MdGQu2A1K+cPwhAGk=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling>=1.27,<1.34" "hatchling>=1.27"
  ''; # there is no fix at source available

  build-system = [ hatchling ];

  dependencies = [
    entroly-core
    httpx
    mcp_1
    pyyaml
    starlette
    truststore
    uvicorn
  ];

  pythonImportsCheck = [ "entroly" ];

  nativeCheckInputs = [
    gitMinimal
    pytestCheckHook
    versionCheckHook
  ];

  enabledTestPaths = [ "tests/" ];

  disabledTests = [
    # Standalone verification script that runs on import and calls sys.exit()
    "readme_features_langfuse"
    # Sandbox-incompatible: require git, installed console script, MCP stdio server,
    # or make environment-specific assumptions that fail in the Nix build sandbox.
    "agentic_task_miner"
    # Flaky under load in the Nix sandbox: the 5 s timeout can race python process startup.
    "run_git_captures_to_a_file_not_a_pipe"
    "closed_set_selection_frontier_benchmark"
    "codebase_graph"
    "commit_identity_guard"
    "compression_retrieval_store"
    "context_check"
    "context_efficiency_openai"
    "cross_agent_matched"
    "deep_dogfood_runtime"
    "dependency_closure_integrity_benchmark"
    "doctor_launcher_identity"
    "evidence_applicability"
    "evidence_locator"
    "first_run_project_footprint"
    "handoff_authority"
    "lobehub_score_audit"
    "mcp_discovery_surfaces"
    "mcp_entrypoint_dogfood"
    "mcp_protocol"
    "mcp_startup"
    "mcp_tools_reach_their_backends"
    "no_stale_version_declarations"
    "no_unsupported_theory_claims"
    "ownership_matrix"
    "pilot_runtime_identity"
    "proof_bundle"
    "proof_guided_manifest"
    "proof_guided_surfaces"
    "real_commit_pilot"
    "receipt_backend_parity"
    "receipt_fragment_byte_fidelity"
    "receipt_fragment_fidelity_benchmark"
    "receipt_path_containment"
    "recovery_default_wiring"
    "recovery_python_definition"
    "release_publish_recovery"
    "release_surface"
    "repository_intelligence_cli"
    "repository_verified_context"
    "repository_verified_git_diff"
    "resolution_override"
    "sdk_content_aware"
    "security_hardening"
    "serve_stops_when_signalled"
    "session_protection_visibility"
    "skill_benchmark_evidence"
    "structure_resolution"
    "task_dream"
    "temp_fallback_is_private"
    "verified_code_context_benchmark"
    "verify_claims_checks_can_fail"
    "verify_claims_degraded"
    "version_surfaces_are_complete"
    "witness_fail_closed_audit"
    "workflow_path_filters_are_live"
    "work_graph_autostart_and_watch"
    "work_graph_cli_interrupted_e2e"
    "work_graph_content_digest"
    "work_graph_cross_agent_recovery"
    "work_graph_cross_language_digest_parity"
    "work_graph_explicit_handoff_e2e"
    "work_graph_identity"
    "work_graph_interrupted_agent_e2e"
    "work_graph_interrupted_agent"
    "work_graph_multiprocess"
    "work_graph_path_policy"
    "work_graph_recovery_trust_gate"
    "work_graph_repo"
    "work_graph_review"
    "work_graph_store"
    "work_resume_selection"
  ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^entroly-v(.*)$"
      ];
    };
    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    changelog = "https://github.com/juyterman1000/entroly/releases/tag/${finalAttrs.src.tag}";
    description = "Information-theoretic context optimization for AI coding agents";
    homepage = "https://github.com/juyterman1000/entroly";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.guelakais ];
    mainProgram = "entroly";
  };
})
