{
  lib,
  rustPlatform,
  fetchFromGitHub,
  git,
  pkg-config,
  zstd,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cdxgen-rusi";
  version = "4.7.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cdxgen";
    repo = "cdxgen-plugins-bin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cxm/RQzmE5bRBtAetHcckx16h82sxLdyNnRZaH2NttI=";
  };

  sourceRoot = "${finalAttrs.src.name}/thirdparty/rusi";

  cargoHash = "sha256-5K3oVQlVRyn5HgFnWlXzkoCw8hMhzXfBupMwCKkfSq4=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  nativeCheckInputs = [ git ];

  # Skip tests that require crates.io/network access for external fixture
  # projects, and timing-sensitive scaling benchmarks that flake on busy CI.
  checkFlags = [
    "--skip=a_missing_crate_is_named_and_not_requested"
    "--skip=evidence::tests::merging_thousands_of_evidence_items_grows_linearly"
    "--skip=tests::a_compiler_signal_replaces_the_stable_signal_at_one_position"
    "--skip=tests::a_file_the_compiler_run_missed_keeps_its_macro_note"
    "--skip=tests::a_source_read_inside_a_macro_reaches_a_sink_outside_it"
    "--skip=tests::ambiguous_macro_use_extern_crates_record_candidates"
    "--skip=tests::asymmetric_cbom_fixture_emits_ring_rsa_and_ed25519_evidence"
    "--skip=tests::compiler_coverage_replaces_the_stable_macro_call_and_drops_its_note"
    "--skip=tests::crypto_flow_with_as_bytes_produces_slices"
    "--skip=tests::hostile_invocations_across_many_files_stop_at_the_analysis_budget"
    "--skip=tests::macro_zoo_declares_and_expands_every_scoping_shape"
    "--skip=tests::macro_zoo_dependency_macros_become_calls_and_edges"
    "--skip=tests::macro_zoo_expands_workspace_macros_into_evidence"
    "--skip=tests::macro_zoo_expansion_evidence_sits_at_the_invocation_site"
    "--skip=tests::macro_zoo_glob_reexports_resolve_without_workspace_diagnostic"
    "--skip=tests::macro_zoo_hygiene_covers_if_let_closure_and_match_bindings"
    "--skip=tests::macro_zoo_hygiene_keeps_the_caller_binding"
    "--skip=tests::modern_cbom_fixture_emits_chacha_and_sha1_evidence"
    "--skip=tests::real_cbom_fixture_emits_crypto_evidence"
  ];

  env = {
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # offline.rs starts a loopback HTTP recorder.
  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Rust source analysis inspector emitting call graphs and data-flow slices for cdxgen and dep-scan";
    homepage = "https://github.com/cdxgen/cdxgen-plugins-bin/tree/main/thirdparty/rusi";
    changelog = "https://github.com/cdxgen/cdxgen-plugins-bin/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    teams = with lib.teams; [ ngi ];
    mainProgram = "rusi";
  };
})
