{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  gitMinimal,
  aws-lc,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-generate";
  version = "0.25.1";

  src = fetchFromGitHub {
    owner = "cargo-generate";
    repo = "cargo-generate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rkzCfHT1zfUbfao3ejeHVj5akBjx/JCxAeuKN/Kjh48=";
  };

  cargoHash = "sha256-RIMRgv0XSyMIxy7bW5ot+Ymyn7qSW5YALuqOL9ArxRM=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  nativeCheckInputs = [ gitMinimal ];

  preCheck = ''
    export HOME=$(mktemp -d) USER=nixbld
    git config --global user.name Nixbld
    git config --global user.email nixbld@localhost.localnet
  '';

  # Exclude some tests that don't work in sandbox:
  # - favorites_default_to_git_if_not_defined: requires network access to github.com
  # - should_canonicalize: the test assumes that it will be called from the /Users/<project_dir>/ folder on darwin variant.
  checkFlags = [
    "--skip=favorites::favorites_default_to_git_if_not_defined"
    "--skip=git_instead_of::should_read_the_instead_of_config_and_rewrite_an_git_at_url_to_https"
    "--skip=git_instead_of::should_read_the_instead_of_config_and_rewrite_an_ssh_url_to_https"
    "--skip=git_over_ssh::it_should_retrieve_the_private_key_from_ssh_agent"
    "--skip=git_over_ssh::it_should_support_a_public_repo"
    "--skip=git_over_ssh::it_should_use_a_ssh_key_provided_by_identity_argument"
    # require access to github.com
    "--skip=git::gix::tests::test_cloning_a_repo"
    "--skip=git::gix::tests::test_cloning_a_repo_at_revision"
    "--skip=git::gix::tests::test_cloning_a_repo_with_a_specific_branch"
    # stderr doesn't quite match what is expected, slightly malformed test
    "--skip=hooks_and_rhai::it_fails_when_a_system_command_returns_non_zero_exit_code"
    "--skip=hooks_and_rhai::it_fails_when_it_cant_execute_system_command"
    # failing proxy tests
    "--skip=proxy::http_proxy_in_gitconfig_is_honored"
    "--skip=proxy::https_proxy_in_gitconfig_is_honored"
    "--skip=proxy::socks5_proxy_in_gitconfig_is_honored"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=utils::tests::should_canonicalize"
  ];

  meta = {
    description = "Tool to generate a new Rust project by leveraging a pre-existing git repository as a template";
    mainProgram = "cargo-generate";
    homepage = "https://github.com/cargo-generate/cargo-generate";
    changelog = "https://github.com/cargo-generate/cargo-generate/blob/v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      turbomack
      matthiasbeyer
    ];
  };
})
