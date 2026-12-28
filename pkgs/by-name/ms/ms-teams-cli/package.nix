{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  cacert,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ms-teams-cli";
  version = "0.14.0";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "osodevops";
    repo = "ms-teams-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b61CjzEnUqzTNHqNJH14rQON/vXXoMlkKfDbA9B9cxI=";
  };

  cargoHash = "sha256-kJWPvyeLXvmykqdIslREByKvTREhATRfIUjG/8JlSE0=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
  ];

  nativeCheckInputs = [ cacert ];

  # buildRustPackage sets RUST_LOG="" by default, which causes tracing_subscriber
  # to suppress warn! logs that the CLI tests assert on.
  preCheck = ''
    unset RUST_LOG
  '';

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # rustls-platform-verifier calls Security.framework (trustd), which is
    # blocked in the Darwin Nix sandbox (OSStatus -26276).
    "--skip=a_command_holds_presence_through_set_presence_when_asked"
    "--skip=a_command_sends_no_presence_write_by_default"
    "--skip=a_root_trusted_through_ssl_cert_file_gets_requests_through_an_inspecting_proxy"
    "--skip=chat_members_add_keeps_the_location_id_when_the_read_back_fails"
    "--skip=chat_members_add_reads_the_member_back_after_an_empty_201"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A fast, single-binary Microsoft Teams CLI built in Rust — agent-first design, structured JSON output, real-time webhooks, and full Graph API coverage";
    homepage = "https://github.com/osodevops/ms-teams-cli";
    changelog = "https://github.com/osodevops/ms-teams-cli/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "ms-teams-cli";
  };
})
