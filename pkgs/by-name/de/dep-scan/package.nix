{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  python3Packages,
  writableTmpDirAsHomeHook,
  cacert,
  cdxgen,
  gitMinimal,
  jq,
  oras,
  perl,
  runCommand,
  versionCheckHook,
  dep-scan,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "owasp-depscan";
  version = "7.0.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "owasp-dep-scan";
    repo = "dep-scan";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ygpoh8E2TvYqNoZxOR8NnlE6RptmYE9Vlxv343dzmm4=";
  };

  build-system = with python3Packages; [ setuptools ];

  postPatch = ''
    patchShebangs contrib/repotests/publish.sh
    substituteInPlace test/test_cdx_audit.py \
      --replace-fail "#!/usr/bin/env python3" "#!${python3Packages.python.interpreter}"
    substituteInPlace test/test_repotests_validator.py \
      --replace-fail "#!/usr/bin/env bash" "#!${stdenv.shell}"
  '';

  pythonRelaxDeps = [
    "defusedxml"
    "httpx"
    "tomlkit"
  ];

  dependencies = with python3Packages; [
    appthreat-vulnerability-db
    custom-json-diff
    cvss
    defusedxml
    ds-analysis-lib
    ds-server-lib
    ds-xbom-lib
    httpx
    jinja2
    oras
    packageurl-python
    pygithub
    pyyaml
    quart
    rich
    tomlkit
  ];

  optional-dependencies = with python3Packages; {
    mcp = [ mcp ] ++ mcp.optional-dependencies.cli;
  };

  nativeCheckInputs =
    with python3Packages;
    [
      cdxgen
      gitMinimal
      httpretty
      mcp
      perl
      pytest-asyncio
      pytest-cov-stub
      pytestCheckHook
      writableTmpDirAsHomeHook
    ]
    ++ mcp.optional-dependencies.cli;

  preCheck = ''
    export PATH="$out/bin:$PATH"
    export NO_COLOR=1
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckProgramArg = "version";
  versionCheckKeepEnvironment = [ "HOME" ];
  doInstallCheck = true;

  pythonImportsCheck = [ "depscan" ];

  # Heavy test suite (~20 min), moved to passthru.tests.pytest
  doCheck = false;

  disabledTests = [
    # Test is not present
    "test_query_metadata2"
    # AssertionError
    "test_validate_remote_url_accepts_plain_public_url"
    # Requires unpackaged atom-tools
    "test_golem_package_join_names_the_package_and_the_grain"
    "test_golem_package_on_a_flow_that_reaches_an_endpoint_answers_likely"
    "test_golem_package_without_flows_answers_unknown_not_unreachable"
    "test_golem_weakness_finding_reads_the_join_answer"
    "test_rusi_function_join_states_the_grain"
    "test_rusi_material_in_no_endpoint_closure_answers_unknown_with_callers"
    # Requires optional blint >= 4.2.2
    "test_blints_own_functions_mark_the_overlay_hit_as_a_package_version"
    "test_why_states_the_suppressed_entries_and_the_rules_not_run"
    "test_src_dir_boms_is_passed_only_to_an_sbom_that_takes_it"
    "test_the_installed_blint_sbom_takes_src_dir_boms"
    "test_why_states_blints_memory_safety_facts_for_a_binary"
    "test_blintdb_status_reads_the_path_without_importing_blint"
    # Expects a .git checkout of the source repository
    "test_every_fixture_is_checked_out_without_line_ending_conversion"
    "test_every_command_of_a_guide_runs_and_says_what_the_page_quotes"
    "test_a_block_that_changes_the_repository_fails_even_when_the_text_hides_it"
    # Requires cdx-audit with --offline/--private-namespace/--time-budget-minutes; nixpkgs ships cdxgen 13.7.0 without cdx-audit
    "test_the_three_values_stay_out_of_the_scan_directory"
  ];

  # depscan --src shiftleft/scan-slim -o containertests -t docker
  #
  # WARNING [2025-07-28 20:17:35,654] cdxgen command not found. Please install using npm install @cyclonedx/cdxgen or set PATH variable
  # WARNING [2025-07-28 20:17:35,654] /nix/store/56bxjw4rgdqa82f61w70z92qq6b14ass-dep-scan-5.5.0/lib/python3.13/site-packages/depscan/lib/local_bin/cdxgen command not found. Please install using npm install @cyclonedx/cdxgen or set PATH variable
  # INFO [2025-07-28 20:17:35,654] Generating Software Bill-of-Materials for container image shiftleft/scan-slim. This might take a few mins ...
  # WARNING [2025-07-28 20:17:35,654] Unable to locate cdxgen command.
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      cdxgen
    ])
  ];

  passthru = {
    # AppThreat/vdb7 OCI artifacts only keep recent digests so an update script exists
    # to keep this test dataset up to date
    updateScript = ./update.sh;
    vdb = stdenvNoCC.mkDerivation (vdbAttrs: {
      pname = "dep-scan-vdb";
      version = "90d3493b11b5e34cb4d823ed30fb409b0829ffa835a7f517f36fe96cfb585996";

      nativeBuildInputs = [
        cacert
        oras
      ];

      dontUnpack = true;
      dontFixup = true;

      buildCommand = ''
        export HOME="$TMPDIR"
        mkdir -p "$out"
        oras pull --no-tty -o "$out" "ghcr.io/appthreat/vdb7-app-2y@sha256:${vdbAttrs.version}"
        chmod 0644 "$out"/*
      '';

      outputHashAlgo = "sha256";
      outputHashMode = "recursive";
      outputHash = "sha256-3ZJabmXb/HV92Eeu4OlcEvXYIbxeKLSSLfL21u2MPIw=";
    });

    tests = {
      scan =
        runCommand "dep-scan-test"
          {
            nativeBuildInputs = [
              finalAttrs.finalPackage
              jq
            ];
          }
          ''
            mkdir -p vdb
            tar -xf ${finalAttrs.passthru.vdb}/data.index.vdb7.tar.xz -C vdb
            tar -xf ${finalAttrs.passthru.vdb}/data.vdb7.tar.xz -C vdb
            cp ${finalAttrs.passthru.vdb}/vdb.meta vdb/vdb.meta

            export VDB_HOME=$(pwd)/vdb
            export VDB_AGE_HOURS=999999
            export HOME=$(pwd)/home
            mkdir -p "$HOME" reports

            depscan scan ${finalAttrs.src} --reports-dir reports
            jq . reports/*.json

            touch $out
          '';
      # test_v7_serve.py binds loopback sockets during pytest.
      pytest = dep-scan.overridePythonAttrs {
        doCheck = true;
        __darwinAllowLocalNetworking = true;
      };
    };
  };

  meta = {
    description = "Security and risk audit tool based on known vulnerabilities, advisories, and license limitations for project dependencies";
    homepage = "https://github.com/owasp-dep-scan/dep-scan";
    changelog = "https://github.com/owasp-dep-scan/dep-scan/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    teams = [ lib.teams.ngi ];
    mainProgram = "depscan";
  };
})
