{
  lib,
  fetchFromGitHub,
  python3Packages,
  writableTmpDirAsHomeHook,
}:
<<<<<<< HEAD
<<<<<<< HEAD

=======
<<<<<<< HEAD

=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mycli";
  version = "2.20.0";
  pyproject = true;

  # test_ssh_tunnel.py binds to localhost to find a free port; the darwin
  # sandbox blocks loopback networking unless this is enabled
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "dbcli";
    repo = "mycli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jbEbyY5N6IY344sLiY9cjhPbwzHtNUJK4+SXkXU2lqM=";
  };

  pythonRelaxDeps = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    "pycryptodomex"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "pycryptodomex"
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "pygments"
    "pymysql"
    "wcwidth"
    "sqlglot"
    "sqlglotc"
    "sqlparse"
    "click"
    "cryptography"
    "cli_helpers"
    "yaspin"
  ];

  build-system = with python3Packages; [
    setuptools
    setuptools-scm
  ];

  dependencies =
    with python3Packages;
    [
      cli-helpers
      click
      clickdc
      configobj
      cryptography
      jinja2
      keyring
      llm
      prompt-toolkit
      pycryptodomex
      pygments
      pymysql
      pyperclip
      rapidfuzz
      sqlglot
      sqlparse
      pyfzf
      wcwidth
    ]
    ++ cli-helpers.optional-dependencies.styles
    ++ [ yaspin ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ]
  ++ (with python3Packages; [
    pytestCheckHook
    pytest-random-order
  ]);

  disabledTestPaths = [
    # require optional polars dependency (not packaged)
    "test/pytests/test_polars_transform.py"
    "test/pytests/test_polars_completion.py"
  ];

  pytestFlags = [
    # environment-specific completion keyword differences
    "--deselect=test/pytests/test_smart_completion_public_schema_only.py::test_backticked_column_completion_three_character"
    "--deselect=test/pytests/test_smart_completion_public_schema_only.py::test_backticked_column_completion_two_character"
    "--deselect=test/pytests/test_naive_completion.py::test_function_name_completion"
    # bash completion harness is sensitive to the system bash version and
    # exercises only the static completion script, not the packaged code
    "--deselect=test/pytests/test_bash_completion.py::test_bash_completion_matches_mycli_completion_behavior"
  ];

  meta = {
    description = "Command-line interface for MySQL";
    mainProgram = "mycli";
    longDescription = ''
      Rich command-line interface for MySQL with auto-completion and
      syntax highlighting.
    '';
    homepage = "http://mycli.net";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ jojosch ];
  };
})
