{
  lib,
  python3Packages,
  fetchFromGitHub,
  python3,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "graphify";
  version = "0.9.128";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Graphify-Labs";
    repo = "graphify";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dAywUilkOUHC37PUsevDgoD9ooNuE4v6AlnS09B+LEk=";
  };

  build-system = [
    python3.pkgs.setuptools
  ];

  # The bindings in python3Packages.tree-sitter-grammars track the grammar
  # repos, whose versions drift from the pins upstream declares.
  pythonRelaxDeps = [
    "tree-sitter-fortran"
    "tree-sitter-groovy"
    "tree-sitter-julia"
    "tree-sitter-kotlin"
  ];

  dependencies =
    with python3.pkgs;
    [
      networkx
      numpy
      pyyaml
      rapidfuzz
      tree-sitter
    ]
    ++ (with python3.pkgs.tree-sitter-grammars; [
      tree-sitter-bash
      tree-sitter-c
      tree-sitter-c-sharp
      tree-sitter-cpp
      tree-sitter-elixir
      tree-sitter-fortran
      tree-sitter-go
      tree-sitter-groovy
      tree-sitter-java
      tree-sitter-javascript
      tree-sitter-json
      tree-sitter-julia
      tree-sitter-kotlin
      tree-sitter-lua
      tree-sitter-objc
      tree-sitter-php
      tree-sitter-powershell
      tree-sitter-python
      tree-sitter-ruby
      tree-sitter-rust
      tree-sitter-scala
      tree-sitter-swift
      tree-sitter-typescript
      tree-sitter-verilog
      tree-sitter-zig
    ]);

  optional-dependencies = with python3.pkgs; {
    anthropic = [
      anthropic
    ];
    bedrock = [
      boto3
    ];
    chinese = [
      jieba
    ];
    commonlisp = [
      tree-sitter-grammars.tree-sitter-commonlisp
    ];
    gemini = [
      openai
      tiktoken
    ];
    google = [
      openpyxl
    ];
    kimi = [
      openai
      tiktoken
    ];
    leiden = [
      graspologic-native
    ];
    mcp = [
      anyio
      mcp
      starlette
    ];
    neo4j = [
      neo4j
    ];
    ocaml = [
      tree-sitter-grammars.tree-sitter-ocaml
    ];
    office = [
      openpyxl
      python-docx
    ];
    ollama = [
      openai
    ];
    openai = [
      openai
      tiktoken
    ];
    pascal = [
      tree-sitter-grammars.tree-sitter-pascal
    ];
    pdf = [
      markdownify
      pypdf
    ];
    postgres = [
      psycopg
      tree-sitter-sql
    ];
    robot = [
      robotframework
    ];
    sql = [
      tree-sitter-sql
    ];
    svg = [
      matplotlib
      pillow
    ];
    terraform = [
      tree-sitter-grammars.tree-sitter-hcl
    ];
    video = [
      faster-whisper
      yt-dlp
    ];
    watch = [
      watchdog
    ];
  };

  pythonImportsCheck = [ "graphify" ];

  # `graphify update|extract|cluster-only|label` re-exec the interpreter (`python -m graphify`)
  # with PYTHONHASHSEED=0. The child interpreter needs the graphify package
  # and its dependencies.
  makeWrapperArgs = [
    "--prefix"
    "PYTHONPATH"
    ":"
    "${placeholder "out"}/${python3.sitePackages}:${python3Packages.makePythonPath finalAttrs.propagatedBuildInputs}"
  ];

  # The attribute and the command are `graphify`, but upstream publishes the
  # distribution as `graphifyy`. pythonMetadataCheckPhase resolves the
  # distribution by `pname`, so it cannot find it:
  #   nix-build -E 'with import ./. {};
  #     python3.withPackages (_: [ (python3.pkgs.toPythonModule graphify) ])'
  #   => PackageNotFoundError: No package metadata was found for graphify
  dontCheckPythonMetadata = true;

  meta = {
    description = "AI coding assistant skill. Turn any folder of code, docs, papers, images, or videos into a queryable knowledge graph.";
    homepage = "https://github.com/Graphify-Labs/graphify";
    changelog = "https://github.com/Graphify-Labs/graphify/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [ stunkymonkey ];
    mainProgram = "graphify";
  };
})
