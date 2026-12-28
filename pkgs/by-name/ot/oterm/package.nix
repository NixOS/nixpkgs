{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
  nix-update-script,
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      # mcp v2 breaks fastmcp-slim
      mcp = final.mcp_1;
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "oterm";
  version = "0.26.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ggozad";
    repo = "oterm";
    tag = finalAttrs.version;
    hash = "sha256-ZabbEkTAMrF0EoRuRRdpfB/BX0r0H7jyauoQW4TNXdc=";
  };

  pythonRelaxDeps = true;

  build-system = with pythonPackages; [ hatchling ];

  dependencies =
    with pythonPackages;
    [
      aiosql
      aiosqlite
      ollama
      packaging
      pillow
      pydantic
      pydantic-ai-harness
      pydantic-ai-slim
      python-dotenv
      python-multipart
      textual
      textual-image
      textual-speedups
      textualeffects
      typer
    ]
    ++ pydantic-ai-slim.optional-dependencies.anthropic
    ++ pydantic-ai-slim.optional-dependencies.bedrock
    ++ pydantic-ai-slim.optional-dependencies.cohere
    ++ pydantic-ai-slim.optional-dependencies.duckduckgo
    ++ pydantic-ai-slim.optional-dependencies.google
    ++ pydantic-ai-slim.optional-dependencies.groq
    ++ pydantic-ai-slim.optional-dependencies.huggingface
    ++ pydantic-ai-slim.optional-dependencies.logfire
    ++ pydantic-ai-slim.optional-dependencies.mcp
    ++ pydantic-ai-slim.optional-dependencies.mistral
    ++ pydantic-ai-slim.optional-dependencies.openai
    ++ pydantic-ai-slim.optional-dependencies.web-fetch;

  pythonImportsCheck = [ "oterm" ];

  # Python tests require a HTTP connection to ollama

  # Fails on darwin with: PermissionError: [Errno 1] Operation not permitted: '/var/empty/Library'
  nativeCheckInputs = lib.optionals (!stdenv.hostPlatform.isDarwin) [
    versionCheckHook
  ];

  nativeBuildInputs = [
    installShellFiles
  ];

  preBuild = ''
    export HOME=$(mktemp -d)
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    # The completions are generated in parallel and race to create config.json,
    # so create it beforehand
    $out/bin/oterm --version

    installShellCompletion --cmd oterm \
      --bash <(_OTERM_COMPLETE=source_bash $out/bin/oterm) \
      --fish <(_OTERM_COMPLETE=source_fish $out/bin/oterm) \
      --zsh  <(_OTERM_COMPLETE=source_zsh  $out/bin/oterm)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Text-based terminal client for Ollama";
    homepage = "https://github.com/ggozad/oterm";
    changelog = "https://github.com/ggozad/oterm/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ gaelj ];
    mainProgram = "oterm";
  };
})
