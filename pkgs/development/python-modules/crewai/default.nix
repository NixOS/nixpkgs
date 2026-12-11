{
  lib,
  buildPythonPackage,
  nix-update-script,

  # build-system
  hatchling,

  # dependencies
  aiofiles,
  aiosqlite,
  appdirs,
  cel-python,
  click,
  crewai-cli,
  crewai-core,
  httpx,
  instructor,
  json-repair,
  json5,
  jsonref,
  lancedb,
  mcp,
  openai,
  opentelemetry-api,
  opentelemetry-exporter-otlp-proto-http,
  opentelemetry-sdk,
  openpyxl,
  pdfplumber,
  portalocker,
  pydantic,
  pydantic-settings,
  pyjwt,
  python-dotenv,
  pyyaml,
  qdrant-client,
  regex,
  tokenizers,
  tomli,
  tomli-w,

  # optional-dependencies
  chromadb,
  litellm,

  # tests
  a2a-sdk,
  aiocache,
  anthropic,
  boto3,
  google-genai,
  pytest-asyncio,
  pytest-recording,
  pytest-xdist,
  pytestCheckHook,
  vcrpy,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "crewai";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.15.45";
=======
<<<<<<< HEAD
  version = "1.15.45";
=======
  version = "1.15.52";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.15.52";
=======
  version = "1.15.45";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  inherit (crewai-core) src;

  postPatch =
    # The crewai executable is provided by the crewai-cli package (a dependency);
    # drop the duplicate entry point to avoid a file collision in shared environments.
    ''
      substituteInPlace pyproject.toml \
        --replace-fail 'crewai = "crewai_cli.cli:crewai"' ""
    ''
    # InitFrom was removed from qdrant-client
    + ''
      substituteInPlace src/crewai/rag/qdrant/types.py \
        --replace-fail "    InitFrom," "" \
        --replace-fail "init_from: InitFrom | str" "init_from: str"
    '';

  sourceRoot = "${finalAttrs.src.name}/lib/crewai";

  build-system = [ hatchling ];

  pythonRelaxDeps = [
    "aiofiles"
    "aiosqlite"
    "json-repair"
    "json5"
    "mcp"
    "openai"
    "opentelemetry-api"
    "opentelemetry-exporter-otlp-proto-http"
    "opentelemetry-sdk"
    "portalocker"
    "pydantic"
    "qdrant-client"
    "regex"
    "tomli"
    "tomli-w"
  ];

  pythonRemoveDeps = [
    # Unused, only a security pin
    "oauthlib"
  ];

  dependencies = [
    aiofiles
    aiosqlite
    appdirs
    cel-python
    click
    crewai-cli
    crewai-core
    httpx
    instructor
    json-repair
    json5
    jsonref
    lancedb
    mcp
    openai
    opentelemetry-api
    opentelemetry-exporter-otlp-proto-http
    opentelemetry-sdk
    openpyxl
    pdfplumber
    portalocker
    pydantic
    pydantic-settings
    pyjwt
    python-dotenv
    pyyaml
    qdrant-client
    regex
    tokenizers
    tomli
    tomli-w
  ];

  optional-dependencies = {
    chromadb = [ chromadb ];
    litellm = [ litellm ];
  };

  pythonImportsCheck = [ "crewai" ];

  disabledTestPaths = [
    # Ignore tests that require {chromadb, telemetry, security, test_agent}
    "tests/test_crew.py" # require require API keys
    "tests/rag/chromadb/test_client.py" # issue with chromadb
    "tests/telemetry/test_telemetry.py" # telemetry need network access

    # Spawns `python -I`, which ignores PYTHONPATH
    "tests/rag/config/test_chromadb_optional.py"

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    # Incompatible with mcp 2.x
    "tests/mcp/test_mcp_auth.py"

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # Incompatible with mcp 2.x
    "tests/mcp/test_mcp_auth.py"

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Incompatible with a2a-sdk 1.x
    "tests/a2a"
    "tests/agents/test_a2a_trust_completion_status.py"
    "tests/agents/test_agent_a2a_wrapping.py"

    # Tests requiring optional dependencies
    "tests/llms/test_missing_api_key.py"
    "tests/memory/test_qdrant_search_categories.py"
    "tests/llms/anthropic"
    "tests/llms/azure"
    "tests/llms/bedrock"
    "tests/llms/google"
    "tests/llms/litellm"
    "tests/llms/hooks/test_anthropic_interceptor.py"
    "tests/llms/hooks/test_unsupported_providers.py"
    "tests/mcp/test_amp_mcp.py" # require crewai-tools

    # Tests requiring network/API access
    "tests/llms/openai"
    "tests/telemetry"
    "tests/tracing"
    "tests/test_streaming_integration.py"
    "tests/hooks"
    "tests/llms/hooks/test_openai_interceptor.py"
    "tests/test_llm.py"
    "tests/agents/test_native_tool_calling.py"
    "tests/utilities/test_agent_utils.py"
    "tests/utilities/test_events.py"
    "tests/utilities/test_summarize_integration.py"

    # Tests requiring crewai-tools
    "tests/agents/test_lite_agent.py"

    # Tests requiring crewai-files
    "tests/agents/test_agent_executor.py"
    "tests/llms/test_multimodal.py"
    "tests/llms/test_multimodal_integration.py"
    "tests/test_agent_multimodal.py"
    "tests/test_crew_multimodal.py"
    "tests/test_flow_multimodal.py"
    "tests/tools/agent_tools/test_read_file_tool.py"
    "tests/utilities/test_file_store.py"
    "tests/utilities/test_files.py"
  ];

  disabledTests = [
    # AssertionError - json-repair behaves differently since 0.52.0
    "test_safe_repair_json_unrepairable"
    "test_valid_action_parsing_with_curly_braces"

    # Tests parser
    "test_valid_action_parsing_with_special_characters"

    # Tests agent - require API keys (OpenAI, Anthropic, etc)
    "test_agent_custom_max_iterations"
    "test_agent_error_on_parsing_tool"
    "test_agent_execute_task_basic"
    "test_agent_execute_task_with_context"
    "test_agent_execute_task_with_custom_llm"
    "test_agent_execute_task_with_ollama"
    "test_agent_execute_task_with_planning"
    "test_agent_execute_task_with_planning_refine"
    "test_agent_execute_task_with_tool"
    "test_agent_execute_task_without_planning"
    "test_agent_execution"
    "test_agent_execution_with_specific_tools"
    "test_agent_execution_with_tools"
    "test_agent_from_repository"
    "test_agent_from_repository_override_attributes"
    "test_agent_from_repository_with_invalid_tools"
    "test_agent_function_calling_llm"
    "test_agent_kickoff_multi_step_task_with_planning"
    "test_agent_kickoff_with_planning"
    "test_agent_kickoff_with_planning_disabled"
    "test_agent_kickoff_with_planning_stores_plan_in_state"
    "test_agent_kickoff_without_planning"
    "test_agent_kickoff_without_planning_skips_plan_generation"
    "test_agent_knowledege_with_crewai_knowledge"
    "test_agent_moved_on_after_max_iterations"
    "test_agent_powered_by_new_o_model_family_that_allows_skipping_tool"
    "test_agent_powered_by_new_o_model_family_that_uses_tool"
    "test_agent_remembers_output_format_after_using_tools_too_many_times"
    "test_agent_repeated_tool_usage"
    "test_agent_repeated_tool_usage_check_even_with_disabled_cache"
    "test_agent_respect_the_max_rpm_set"
    "test_agent_respect_the_max_rpm_set_over_crew_rpm"
    "test_agent_step_callback"
    "test_agent_use_specific_tasks_output_as_context"
    "test_agent_with_knowledge_sources"
    "test_agent_with_knowledge_with_no_crewai_knowledge"
    "test_agent_with_ollama_llama3"
    "test_agent_with_only_crewai_knowledge"
    "test_agent_without_max_rpm_respects_crew_rpm"
    "test_cache_hitting"
    "test_custom_llm_temperature_preservation"
    "test_custom_llm_with_langchain"
    "test_disabling_cache_for_agent"
    "test_do_not_allow_crewai_trigger_context_for_first_task_hierarchical"
    "test_ensure_first_task_allow_crewai_trigger_context_is_false_does_not_inject"
    "test_executor_state_contains_plan_after_planning"
    "test_first_task_auto_inject_trigger"
    "test_first_time_user_trace_collection_user_accepts"
    "test_first_time_user_trace_collection_with_timeout"
    "test_first_time_user_trace_consolidation_logic"
    "test_get_knowledge_search_query"
    "test_handle_context_length_exceeds_limit_cli_no"
    "test_kickoff_no_response_format_returns_raw_text"
    "test_kickoff_response_format_with_planning_and_tools"
    "test_kickoff_response_format_without_planning"
    "test_llm_call"
    "test_llm_call_with_all_attributes"
    "test_llm_call_with_ollama_llama3"
    "test_logging_tool_usage"
    "test_planning_creates_minimal_steps_for_multi_step_task"
    "test_planning_disabled_skips_planning"
    "test_planning_handles_sequential_dependency_task"
    "test_reasoning_effort_high_runs_full_observation_pipeline"
    "test_reasoning_effort_low_skips_decide_and_replan"
    "test_task_allow_crewai_trigger_context"
    "test_task_allow_crewai_trigger_context_no_payload"
    "test_task_without_allow_crewai_trigger_context"
    "test_tool_result_as_answer_is_the_final_answer_for_the_agent"
    "test_tool_usage_information_is_appended_to_agent"
    "test_trace_batch_marked_as_failed_on_finalize_error"

    # Tests lite agent - require API keys
    "test_guardrail_is_called_using_callable"
    "test_lite_agent_created_with_correct_parameters"
    "test_guardrail_reached_attempt_limit"
    "test_agent_output_when_guardrail_returns_base_model"
    "test_lite_agent_with_tools"
    "test_lite_agent_structured_output"
    "test_lite_agent_returns_usage_metrics"
    "test_guardrail_is_called_using_string"

    # Tests evaluation - require API keys
    "test_evaluate_current_iteration"
    "test_eval_lite_agent"
    "test_eval_specific_agents_from_crew"
    "test_failed_evaluation"

    # Tests knowledge - missing optional dependencies (docling, embedchain, pandas)
    "test_docling_source"
    "test_multiple_docling_sources"
    "test_excel_knowledge_source"
    # azure-ai-inference
    "test_azure_research_workflow_generates_steps"

    # Test telemetry
    "test_telemetry_fails_due_connect_timeout"

    # Tests crew
    "test_task_tools_override_agent_tools"
    "test_crew_output_file_end_to_end"
    "test_conditional_task_last_task_when_conditional_is_true"
    "test_crew_with_failing_task_guardrails"
    "test_kickoff_for_each_single_input"
    "test_hierarchical_verbose_manager_agent"
    "test_crew_function_calling_llm"
    "test_replay_interpolates_inputs_properly"
    "test_manager_agent_delegating_to_all_agents"
    "test_crew_does_not_interpolate_without_inputs"
    "test_crew_creation"
    "test_delegation_is_not_enabled_if_there_are_only_one_agent"
    "test_tools_with_custom_caching"
    "test_api_calls_throttling"
    "test_multimodal_agent_describing_image_successfully"
    "test_warning_long_term_memory_without_entity_memory"
    "test_replay_with_context"
    "test_crew_verbose_output"
    "test_before_kickoff_callback"
    "test_hierarchical_verbose_false_manager_agent"
    "test_task_with_no_arguments"
    "test_replay_setup_context"
    "test_kickoff_for_each_multiple_inputs"
    "test_conditional_task_last_task_when_conditional_is_false"
    "test_crew_with_delegating_agents"
    "test_agents_do_not_get_delegation_tools_with_there_is_only_one_agent"
    "test_multimodal_agent_live_image_analysis"
    "test_hierarchical_process"
    "test_crew_kickoff_usage_metrics"
    "test_disabled_memory_using_contextual_memory"
    "test_ensure_exchanged_messages_are_propagated_to_external_memory"
    "test_agent_usage_metrics_are_captured_for_hierarchical_process"
    "test_crew_log_file_output"
    "test_before_kickoff_without_inputs"
    "test_cache_hitting_between_agents"
    "test_crew_kickoff_streaming_usage_metrics"
    "test_async_crews_thread_safety"
    "test_valid_action_parsing_with_unbalanced_quotes"
    "test_valid_action_parsing_with_angle_brackets"
    "test_valid_action_parsing_with_mixed_quotes"
    "test_valid_action_parsing_with_parentheses"
    "test_parsing_with_whitespace"
    "test_valid_action_parsing_special_characters"
    "test_parsing_with_special_characters"
    "test_valid_action_parsing_with_newlines"
    "test_valid_action_parsing_with_nested_quotes"
    "test_valid_action_parsing_with_quotes"
    "test_valid_action_parsing_with_escaped_characters"
    "test_create_crew"

    # Tests LLM - require API keys
    "test_anthropic_research_workflow_generates_steps"
    "test_gemini_models"
    "test_gemini_research_workflow_generates_steps"
    "test_gemma3"
    "test_gpt_4_1"
    "test_handle_streaming_tool_calls"
    "test_handle_streaming_tool_calls_no_available_functions"
    "test_handle_streaming_tool_calls_no_tools"
    "test_handle_streaming_tool_calls_with_error"
    "test_llm_call_when_stop_is_unsupported"
    "test_llm_call_when_stop_is_unsupported_when_additional_drop_params_is_provided"
    "test_llm_call_with_message_list"
    "test_llm_call_with_string_input"
    "test_llm_call_with_string_input_and_callbacks"
    "test_llm_call_with_tool_and_message_list"
    "test_llm_call_with_tool_and_string_input"
    "test_llm_callback_replacement"
    "test_o3_mini_reasoning_effort_high"
    "test_o3_mini_reasoning_effort_low"
    "test_o3_mini_reasoning_effort_medium"
    "test_openai_research_workflow_generates_steps"

    # Test main - require git
    "test_publish_when_not_in_sync"

    # Tests project - require embedchain and API keys
    "test_before_kickoff_modification"
    "test_before_kickoff_with_none_input"
    "test_multiple_before_after_kickoff"
    "test_after_kickoff_modification"
    "test_internal_crew_with_mcp"

    # Tests task - require API keys
    "test_output_json_hierarchical"
    "test_output_pydantic_sequential"
    "test_no_inject_date"
    "test_increment_tool_errors"
    "test_task_execution_times"
    "test_custom_converter_cls"
    "test_save_task_output"
    "test_inject_date"
    "test_output_pydantic_hierarchical"
    "test_json_property_without_output_json"
    "test_task_interpolation_with_hyphens"
    "test_increment_delegations_for_hierarchical_process"
    "test_save_task_json_output"
    "test_output_pydantic_to_another_task"
    "test_output_json_dict_sequential"
    "test_inject_date_custom_format"
    "test_output_json_sequential"
    "test_output_json_to_another_task"
    "test_increment_delegations_for_sequential_process"
    "test_save_task_pydantic_output"
    "test_output_json_dict_hierarchical"
    "test_task_with_max_execution_time"
    "test_task_with_max_execution_time_exceeded"

    # Tests task guardrails
    "test_task_guardrail_process_output"
    "test_guardrail_when_an_error_occurs"
    "test_guardrail_emits_events"

    # Tests tools
    "test_delegate_work"
    "test_delegate_work_with_wrong_co_worker_variable"
    "test_ask_question_with_wrong_co_worker_variable"
    "test_ask_question"
    "test_delegate_work_withwith_coworker_as_array"
    "test_ask_question_with_coworker_as_array"
    "test_max_usage_count_is_respected"
    "test_async_tool_using_within_isolated_crew"
    "test_async_tool_using_decorator_within_flow"
    "test_async_tool_using_decorator_within_isolated_crew"
    "test_async_tool_within_flow"
    "test_ainvoke"

    # Tests tracing
    "test_trace_listener_disabled_when_env_false"
    "test_trace_listener_with_authenticated_user"
    "test_trace_listener_collects_crew_events"
    "test_trace_listener_ephemeral_batch"
    "test_events_collection_batch_manager"

    # Tests utilities
    "test_converter_with_llama3_2_model"
    "test_converter_with_llama3_1_model"
    "test_converter_with_nested_model"
    "test_convert_with_instructions"
    "test_crew_emits_start_kickoff_event"
    "test_crew_emits_test_kickoff_type_event"
    "test_crew_emits_start_task_event"
    "test_llm_emits_call_started_event"
    "test_register_handler_adds_new_handler"
    "test_multiple_handlers_for_same_event"
    "test_llm_emits_event_with_lite_agent"
    "test_tools_emits_finished_events"
    "test_agent_emits_execution_started_and_completed_events"
    "test_crew_emits_end_kickoff_event"
    "test_llm_emits_stream_chunk_events"
    "test_tools_emits_error_events"
    "test_crew_emits_end_task_event"
    "test_stream_llm_emits_event_with_task_and_agent_info"
    "test_llm_no_stream_chunks_when_streaming_disabled"
    "test_llm_emits_event_with_task_and_agent_info"

    # Tests qdrant
    "test_acreate_collection"
    "test_aget_or_create_collection_wrong_client_type"
    "test_aadd_documents_empty_list"
    "test_acreate_collection_already_exists"
    "test_aget_or_create_collection_existing"
    "test_aadd_documents_collection_not_exists"
    "test_acreate_collection_wrong_client_type"
    "test_aadd_documents"
    "test_aadd_documents_wrong_client_type"
    "test_asearch"
    "test_adelete_collection_not_exists"
    "test_asearch_with_filters"
    "test_adelete_collection_wrong_client_type"
    "test_asearch_collection_not_exists"
    "test_areset"
    "test_areset_no_collections"
    "test_aget_or_create_collection_new"
    "test_aadd_documents_with_doc_id"
    "test_asearch_wrong_client_type"
    "test_areset_wrong_client_type"
    "test_adelete_collection"

    # Tests requiring crewai-tools
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_a_platform_ref_amp_cannot_resolve_names_the_app"
    "test_agent_kickoff_async_stops_on_apps_amp_cannot_resolve"
    "test_agent_kickoff_stops_on_apps_amp_cannot_resolve"
    "test_crew_kickoff_async_stops_on_apps_amp_cannot_resolve"
    "test_crew_kickoff_stops_on_apps_amp_cannot_resolve"
    "test_crew_prepare_tools_warns_on_empty_apps"
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_a_failed_connection_names_only_its_own_ref"
    "test_a_platform_ref_amp_cannot_resolve_names_the_app"
    "test_agent_kickoff_async_stops_on_apps_amp_cannot_resolve"
    "test_agent_kickoff_stops_on_apps_amp_cannot_resolve"
    "test_all_platform_tool_refs_resolve_in_one_call_where_the_first_was"
    "test_an_error_without_selectors_names_every_platform_ref"
    "test_crew_kickoff_async_stops_on_apps_amp_cannot_resolve"
    "test_crew_kickoff_stops_on_apps_amp_cannot_resolve"
    "test_crew_prepare_tools_warns_on_empty_apps"
    "test_empty_platform_ref_fails_before_any_platform_call"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    "test_a_platform_ref_amp_cannot_resolve_names_the_app"
    "test_agent_kickoff_async_stops_on_apps_amp_cannot_resolve"
    "test_agent_kickoff_stops_on_apps_amp_cannot_resolve"
    "test_crew_kickoff_async_stops_on_apps_amp_cannot_resolve"
    "test_crew_kickoff_stops_on_apps_amp_cannot_resolve"
    "test_crew_prepare_tools_warns_on_empty_apps"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_get_platform_tools_names_no_app_for_another_failure"
    "test_get_platform_tools_quiet_when_tools_resolve"
    "test_get_platform_tools_raises_for_the_apps_amp_cannot_resolve"
    "test_get_platform_tools_supports_legacy_platform_integration_token"
    "test_get_platform_tools_warning_has_no_cause_without_an_error"
    "test_get_platform_tools_warning_includes_the_resolution_error"
    "test_get_platform_tools_warns_when_apps_resolve_to_zero_tools"
    "test_get_platform_tools_warns_when_no_action_matches_a_selector"
    "test_get_platform_tools_warns_when_token_is_missing"
    "test_non_ok_response_becomes_a_tool_failure"
    "test_ok_response_still_returns_json"
<<<<<<< HEAD
<<<<<<< HEAD
    "test_platform_tool_discovery_errors_are_json_project_errors"
    "test_platform_tool_refs_materialize_multiple_application_tools"
    "test_the_unresolved_apps_warning_names_a_yaml_folded_role_without_the_newline"
=======
<<<<<<< HEAD
<<<<<<< HEAD
    "test_platform_tool_discovery_errors_are_json_project_errors"
    "test_platform_tool_refs_materialize_multiple_application_tools"
    "test_the_unresolved_apps_warning_names_a_yaml_folded_role_without_the_newline"
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_other_platform_errors_name_every_platform_ref"
    "test_platform_tool_discovery_errors_are_json_project_errors"
    "test_platform_tool_refs_materialize_multiple_application_tools"
    "test_the_unresolved_apps_warning_names_a_yaml_folded_role_without_the_newline"
    "test_unresolvable_apps_name_only_their_platform_refs"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    "test_platform_tool_discovery_errors_are_json_project_errors"
    "test_platform_tool_refs_materialize_multiple_application_tools"
    "test_the_unresolved_apps_warning_names_a_yaml_folded_role_without_the_newline"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_unresolved_apps_still_raise_where_user_warnings_are_errors"

    # Tests requiring crewai-files
    "test_declarative_agent_reads_artifacts_as_input_files"
    "test_declarative_artifact_input_that_is_missing_fails_the_step"

    # Incompatible with a2a-sdk 1.x
    "test_a2a_agent_kickoff_async_accepts_artifact"
    "test_a2a_delegation_saves_artifact_once_on_final_output"

    # Incompatible with mcp 2.x
    "test_connect_cancelled_during_initialize_recovers_auth_on_transport_unwind"
    "test_every_text_block_reaches_the_agent"
    "test_http_transport_connect_cancelled_on_enter_recovers_auth_on_exit"
    "test_http_transport_connect_classifies_mixed_exception_group"
    "test_http_transport_connect_raises_authentication_error_for_401"
    "test_http_transport_connect_raises_authentication_error_for_403"
    "test_http_transport_connect_raises_http_error_for_non_auth_status"
    "test_http_transport_connect_timeout_recovers_auth_on_exit"
<<<<<<< HEAD
<<<<<<< HEAD
    "test_non_text_blocks_become_placeholders"
    "test_remaining_block_types"
=======
<<<<<<< HEAD
<<<<<<< HEAD
    "test_non_text_blocks_become_placeholders"
    "test_remaining_block_types"
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_http_transport_opens_the_sdk_context_in_the_calling_task"
    "test_non_text_blocks_become_placeholders"
    "test_remaining_block_types"
    "test_url_path_keeps_other_tools_and_warns"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    "test_non_text_blocks_become_placeholders"
    "test_remaining_block_types"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    # uv fails in the sandbox
    "test_json_runner_imports_with_older_project_env_crewai_core"
    "test_the_crew_crewai_eval_runs_pins_the_machines_proxy_not_the_project_envs"

    # Tests requiring network
    "test_agent_events_have_event_ids"
    "test_agent_kickoff_async_delegates_to_a2a"
    "test_agent_kickoff_returns_lite_agent_output"
    "test_agent_kickoff_with_failed_a2a_endpoint"
    "test_agent_max_iterations_stops_loop"
    "test_agent_without_a2a_works_normally"
    "test_agent_without_tools_no_thought_in_output"
    "test_anthropic_agent_with_native_tool_calling"
    "test_anthropic_streaming_emits_tool_call_events"
    "test_crew_completed_after_started"
    "test_crew_events_have_event_ids"
    "test_crew_memory_with_google_vertex_embedder"
    "test_crew_parent_is_method"
    "test_fetch_agent_card"
    "test_flow_events_have_ids"
    "test_gemini_agent_with_native_tool_calling"
    "test_gemini_streaming_emits_tool_call_events"
    "test_gemini_streaming_multiple_tool_calls_unique_ids"
    "test_llm_events_have_parent"
    "test_max_usage_count_limit_enforced_in_native_tool_calling"
    "test_max_usage_count_tracked_in_native_tool_calling"
    "test_method_parent_is_flow"
    "test_native_tool_calling_error_handling"
    "test_openai_agent_with_native_tool_calling"
    "test_openai_native_tool_calling_token_usage"
    "test_openai_streaming_emits_tool_call_events"
    "test_polling_completes_task"
    "test_second_crew_after_first"
    "test_send_message_and_get_response"
    "test_simple_task_clean_output"
    "test_streaming_completes_task"
    "test_streaming_distinguishes_text_and_tool_calls"
    "test_task_output_includes_messages"
    "test_task_parent_is_crew"
    "test_tasks_have_correct_crew_parents"
    "test_tool_call_event_accumulates_arguments"
    "test_tool_call_events_have_consistent_tool_id"
    "test_tool_usage_increments_after_successful_execution"
    "test_two_crews_have_different_ids"

    # Not work with nixpkgs-review
    "test_concurrent_ainvoke_calls"

    # Tests requiring missing dependency azure-ai-inference
    "test_azure_agent_with_native_tool_calling"
    "test_azure_agent_kickoff_with_tools_mocked"
    "test_azure_streaming_emits_tool_call_events"
    "test_catalog_models_keep_their_window_without_a_warning and azure"
    "test_explicit_context_window_size_is_honored_by_every_provider and azure"

    # Incompatible with qdrant-client 1.20
    "test_client_works_from_another_thread_when_sqlite_checks_threads"

    # Tests time dependent
    "test_older_than"

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    # Fails on Python 3.14
    "test_a_path_too_long_for_the_filesystem_is_refused_without_leaking_the_host_path"

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # Fails on Python 3.14
    "test_a_path_too_long_for_the_filesystem_is_refused_without_leaking_the_host_path"

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Flaky (event order)
    "test_conversational_turn_emits_message_and_route_events"
    "test_same_identifier_creates_new_versions_and_emits_events"
  ];

  nativeCheckInputs = [
    a2a-sdk
    aiocache
    anthropic
    boto3
    chromadb
    google-genai
    # litellm is an optional dependency upstream, but the test suite requires it
    litellm
    pytest-asyncio
    pytest-recording
    pytest-xdist
    pytestCheckHook
    vcrpy
    writableTmpDirAsHomeHook
  ];

  pytestFlags = [
    "--override-ini=addopts="
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^([0-9]+\\.[0-9]+\\.[0-9]+)$"
    ];
  };

  meta = {
    description = "Framework for orchestrating role-playing, autonomous AI agents";
    homepage = "https://github.com/crewAIInc/crewAI";
    changelog = "https://github.com/crewAIInc/crewAI/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ liberodark ];
    platforms = lib.platforms.linux;
  };
})
