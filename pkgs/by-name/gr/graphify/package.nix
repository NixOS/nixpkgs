{
  lib,
  python3Packages,
  fetchFromGitHub,
  python3,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "graphify";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.9.91";
=======
<<<<<<< HEAD
  version = "0.9.91";
=======
  version = "0.9.128";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.9.128";
=======
  version = "0.9.91";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Graphify-Labs";
    repo = "graphify";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-rVR7VNV95vrftrym4gBG6Tib4Dae4fIYnTO0X0dkZIk=";
=======
<<<<<<< HEAD
    hash = "sha256-rVR7VNV95vrftrym4gBG6Tib4Dae4fIYnTO0X0dkZIk=";
=======
    hash = "sha256-dAywUilkOUHC37PUsevDgoD9ooNuE4v6AlnS09B+LEk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-dAywUilkOUHC37PUsevDgoD9ooNuE4v6AlnS09B+LEk=";
=======
    hash = "sha256-rVR7VNV95vrftrym4gBG6Tib4Dae4fIYnTO0X0dkZIk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      pyyaml
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      pyyaml
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    leiden = [
      graspologic
    ];
    mcp = [
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    leiden = [
      graspologic
    ];
    mcp = [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      mcp
      starlette
    ];
    neo4j = [
      neo4j
    ];
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    ocaml = [
      tree-sitter-grammars.tree-sitter-ocaml
    ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    ocaml = [
      tree-sitter-grammars.tree-sitter-ocaml
    ];
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    office = [
      openpyxl
      python-docx
    ];
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    ollama = [
      openai
    ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    ollama = [
      openai
    ];
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    openai = [
      openai
      tiktoken
    ];
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    pascal = [
      tree-sitter-grammars.tree-sitter-pascal
    ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    pascal = [
      tree-sitter-grammars.tree-sitter-pascal
    ];
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pdf = [
      markdownify
      pypdf
    ];
    postgres = [
      psycopg
<<<<<<< HEAD
<<<<<<< HEAD
    ];
    svg = [
      matplotlib
=======
<<<<<<< HEAD
<<<<<<< HEAD
    ];
    svg = [
      matplotlib
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    ];
    svg = [
      matplotlib
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
