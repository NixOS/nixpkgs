{
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  fetchpatch,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchpatch,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  lib,
  stdenv,
  rustPlatform,
  versionCheckHook,
  installShellFiles,
  nix-update-script,
  pkg-config,
  libgit2,
  neovim,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "teamtype";
  version = "0.9.3";

  src = fetchFromGitHub {
    owner = "teamtype";
    repo = "teamtype";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xuTE9h/4gswm136VeWgaQPqg8SXQSfJNOPY0KbH+7DU=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  patches = [
    # Support neovim 0.13 (vim.lsp.util._get_line_byte_from_position was removed)
    # https://github.com/teamtype/teamtype/pull/671
    (fetchpatch {
      name = "support-neovim-0.13.patch";
      url = "https://github.com/teamtype/teamtype/commit/243de392936882a89e6e1f9632e621ce06073ed2.patch";
      hash = "sha256-DHIb2jKEh295wpjpr1Bpjvw/b/NYL+cJm8NmI0sZzLA=";
    })
  ];

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cargoHash = "sha256-18RE2NsEj5hV14n95c/WDOG951pFWZFYqgX22OH8aSo=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    libgit2
  ];

  postInstall = ''
    installManPage \
      target/manpages/teamtype.1 \
      target/manpages/teamtype-client.1 \
      target/manpages/teamtype-join.1 \
      target/manpages/teamtype-share.1

    installShellCompletion --bash target/completions/teamtype.bash
    installShellCompletion --zsh target/completions/_teamtype
    installShellCompletion --fish target/completions/teamtype.fish
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  nativeCheckInputs = [
    neovim
    writableTmpDirAsHomeHook
  ];

  preCheck = ''
    substituteInPlace .cargo/config.toml \
      --replace-fail 'target/debug/teamtype' 'target/${stdenv.hostPlatform.rust.rustcTarget}/release/teamtype'
  '';

  # watcher tests use FSEvents which hangs in the macOS sandbox
  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=watcher::"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Real-time co-editing of local text files";
    homepage = "https://teamtype.github.io/teamtype/";
    downloadPage = "https://github.com/teamtype/teamtype";
    changelog = "https://github.com/teamtype/teamtype/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.agpl3Plus;
    mainProgram = "teamtype";
    teams = [ lib.teams.ngi ];
    maintainers = with lib.maintainers; [
      alerque
      ethancedwards8
      prince213
    ];
  };
})
