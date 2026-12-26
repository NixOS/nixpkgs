{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  llama-cpp,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      # Upstream requires mcp < 2: it uses `FastMCP` and `streamablehttp_client`, which mcp v2 removed
      mcp = final.mcp_1;
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "plamo-translate";
  version = "1.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pfnet";
    repo = "plamo-translate-cli";
    tag = finalAttrs.version;
    hash = "sha256-55Q9uSTMPWVTDpVzGEk4vZOXB+WlIg2dPSpgZZQx1QI=";
  };

  build-system = with pythonPackages; [ hatchling ];

  pythonRelaxDeps = [ "mlx-lm" ];

  dependencies =
    with pythonPackages;
    [
      httpx
      huggingface-hub
      mcp
      transformers
    ]
    ++ mcp.optional-dependencies.cli
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      mlx-lm
      numba
    ];

  # The llama.cpp backend runs `llama-server`, which upstream expects the user to install.
  # This backend is the default where MLX is unavailable (e.g. Linux), and is selectable
  # with `--backend-type llama.cpp` on Apple Silicon.
  makeWrapperArgs = [
    "--set-default"
    "PLAMO_TRANSLATE_CLI_LLAMA_SERVER"
    (lib.getExe' llama-cpp "llama-server")
  ];

  nativeCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ (with pythonPackages; [
    jinja2
    pytestCheckHook
  ]);

  # - tests/test_cli.py runs the `plamo-translate` executable
  # - tests/test_model_selection.py expects MLX to be the default backend. Where MLX is
  #   unavailable (e.g. Linux), it is the default only with the mock server, as in upstream CI.
  preCheck = ''
    export PATH="$out/bin:$PATH"
    export PLAMO_TRANSLATE_CLI_USE_MOCK_SERVER=1
  '';

  disabledTestPaths = [
    # Need network access (download the real models)
    "tests/test_cli_integration.py"
    "tests/test_llama_cpp_integration.py"
  ];

  disabledTests = [
    # Uses a PLaMo 2 MLX export, which mlx-lm >= 0.32 can't load (upstream pins mlx-lm < 0.32)
    "test_standalone_export_matches_corrected_cli_model"
  ];

  # Tests run an MCP server on localhost
  __darwinAllowLocalNetworking = true;

  pythonImportsCheck = [ "plamo_translate" ];

  meta = {
    description = "CLI for local machine translation with PFN's PLaMo translation models";
    homepage = "https://github.com/pfnet/plamo-translate-cli";
    changelog = "https://github.com/pfnet/plamo-translate-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ryota2357 ];
    mainProgram = "plamo-translate";
  };
})
