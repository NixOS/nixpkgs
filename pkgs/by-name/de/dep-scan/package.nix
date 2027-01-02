{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  python3Packages,
  writableTmpDirAsHomeHook,
  cacert,
  cargo,
  cdxgen,
  cdxgen-golem,
  cdxgen-kosi,
  cdxgen-rusi,
  dosai,
  dotnetCorePackages,
  edga,
  gitMinimal,
  go,
  jq,
  oras,
  perl,
  runCommand,
  rustc,
  versionCheckHook,
  dep-scan,
  fullTestSuite ? false,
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
    ext = [ atom-tools ];
    mcp = [ mcp ] ++ mcp.optional-dependencies.cli;
  };

  nativeCheckInputs =
    with python3Packages;
    [
      atom-tools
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
    ++ mcp.optional-dependencies.cli
    ++ lib.optionals fullTestSuite [
      cargo
      cdxgen-golem
      cdxgen-kosi
      cdxgen-rusi
      dosai
      dotnetCorePackages.sdk_11_0
      edga
      go
      rustc
    ];

  preCheck = ''
    export PATH="$out/bin:$PATH"
    export NO_COLOR=1
  ''
  + lib.optionalString fullTestSuite ''
    export GOLEM_CMD="${lib.getExe cdxgen-golem}"
    export GOCACHE="$TMPDIR/gocache"
    export GOPATH="$TMPDIR/gopath"
    # Keep GOFLAGS unset globally for test_golem_runner, but define it in
    # golem_env so xbom_lib.golem lets go use real-cve-app/vendor offline.
    substituteInPlace test/test_golem_integration.py \
      --replace-fail \
        'monkeypatch.setenv(golem_mod.GOLEM_BINARY_ENV, GOLEM_BIN)' \
        'monkeypatch.setenv(golem_mod.GOLEM_BINARY_ENV, GOLEM_BIN); monkeypatch.setenv("GOFLAGS", "")'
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
  doCheck = fullTestSuite;

  # test_v7_serve.py binds loopback sockets during pytest.
  __darwinAllowLocalNetworking = fullTestSuite;

  disabledTests = [
    # Test is not present
    "test_query_metadata2"
    # AssertionError
    "test_validate_remote_url_accepts_plain_public_url"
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
    # Requires network access (queries live npm registry or crates.io via cargo/cdxgen)
    "test_private_namespace_produces_a_dependency_confusion_finding"
    "test_cdxgen_to_depscan_rustsec_app_end_to_end"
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
      pytest = dep-scan.override { fullTestSuite = true; };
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
