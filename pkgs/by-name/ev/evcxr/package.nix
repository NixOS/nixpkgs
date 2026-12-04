{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,

  # nativeBuildInputs
  cmake,
  makeWrapper,
  pkg-config,

  # buildInputs
  libiconv,

  # binPath
  cargo,
  gcc,
  rustc,

  # On non-darwin, `mold` is the default linker, but it's broken on Darwin.
  mold-unwrapped,
  withMold ? with stdenv.hostPlatform; isUnix && !isDarwin,

  #passthru
  nix-update-script,
  python3Packages,
  runCommand,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "evcxr";
  version = "0.23.0";

  src = fetchFromGitHub {
    owner = "evcxr";
    repo = "evcxr";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-46ViRBLN+dkrMwxvKKfyW03e/DcFz3chyY/Qng2go+A=";
  };

  cargoHash = "sha256-48ro+KhIvjoQFggPZZ6lTzWY1Nh2x7hELjcDuD5PHAY=";

  env.RUST_SRC_PATH = "${rustPlatform.rustLibSrc}";

  nativeBuildInputs = [
    cmake
    makeWrapper
    pkg-config
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  __structuredAttrs = true;

  strictDeps = true;

  checkFlags = [
    # outdated rust-analyzer (disabled, upstream)
    # https://github.com/evcxr/evcxr/blob/fcdac75f49dcab3229524e671d4417d36c12130b/evcxr/tests/integration_tests.rs#L741
    # https://github.com/evcxr/evcxr/issues/295
    "--skip=partially_inferred_variable_type"
    # fail, but can't reproduce in the REPL
    "--skip=code_completion"
    "--skip=save_and_restore_variables"
  ];

  # Some tests fail when types aren't explicitly specified, but which can't be
  # reproduced inside the REPL.
  # Likely related to https://github.com/evcxr/evcxr/issues/295
  postConfigure = ''
    substituteInPlace evcxr/tests/integration_tests.rs \
      --replace-fail "let var2 = String" "let var2: String = String"           `# code_completion` \
      --replace-fail "let a = vec" "let a: Vec<i32> = vec"                     `# function_panics_{with,without}_variable_preserving` \
      --replace-fail "let a = Some(" "let a: Option<String> = Some("           `# moved_value` \
      --replace-fail "let a = \"foo\"" "let a: String = \"foo\""               `# statement_and_expression` \
      --replace-fail "let owned = \"owned\"" "let owned:String = \"owned\""    `# question_mark_operator` \
      --replace-fail "let mut owned_mut =" "let mut owned_mut: String ="
  '';

  postInstall =
    let
      wrap = exe: ''
        wrapProgram $out/bin/${exe} \
          --prefix PATH : ${
            lib.makeBinPath (
              [
                cargo
                gcc
                rustc
              ]
              ++ lib.optional withMold mold-unwrapped
            )
          } \
          --set-default RUST_SRC_PATH "$RUST_SRC_PATH"
      '';
    in
    ''
      ${wrap "evcxr"}
      ${wrap "evcxr_jupyter"}
      rm $out/bin/testing_runtime
      rm $out/bin/print_performance_info

      mkdir -p $out/share/jupyter/kernels/rust
      cat > $out/share/jupyter/kernels/rust/kernel.json << EOF
      {
        "argv": [
          "$out/bin/evcxr_jupyter",
          "--control_file",
          "{connection_file}"
        ],
        "display_name": "Rust",
        "language": "rust",
        "interrupt_mode": "message"
      }
      EOF
    '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck
    test -x "$out/bin/evcxr_jupyter"
    runHook postInstallCheck
  '';

  passthru = {
    tests.notebook =
      runCommand "evcxr-jupyter-notebook-test"
        {
          nativeBuildInputs = with python3Packages; [
            jupyter-client
            nbclient
            nbformat
          ];
        }
        ''
          export HOME=$TMPDIR

          cat > test.py <<'PY'
          import nbformat
          from nbclient import NotebookClient

          nb = nbformat.v4.new_notebook()
          nb.metadata.kernelspec = {
              "display_name": "Rust",
              "language": "rust",
              "name": "rust",
          }
          nb.cells = [nbformat.v4.new_code_cell('println!("{}", 2 + 3);')]

          client = NotebookClient(nb, timeout=120, kernel_name="rust", resources={"metadata": {"path": "$TMPDIR"}})
          client.execute()

          outputs = nb.cells[0].outputs
          text = ""
          for o in outputs:
              if "text" in o:
                  t = o["text"]
                  text += "".join(t) if isinstance(t, list) else t
              if "data" in o:
                  for v in o["data"].values():
                      text += "".join(v) if isinstance(v, list) else str(v)
          assert "5" in text, outputs
          PY

          JUPYTER_PATH=${finalAttrs.finalPackage}/share/jupyter python3 test.py
          touch $out
        '';

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Evaluation context for Rust";
    homepage = "https://github.com/evcxr/evcxr";
    changelog = "https://github.com/evcxr/evcxr/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    maintainers = with lib.maintainers; [
      guelakais
      protoben
      ma27
    ];
    mainProgram = "evcxr";
  };
})
