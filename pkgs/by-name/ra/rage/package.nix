{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchpatch,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rage";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "str4d";
    repo = "rage";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WoMvIuZpDbkr8UWR09fIz0WPQAZxwHK2JxEd2OCCUqQ=";
  };

  patches = [
    (fetchpatch {
      name = "skip-rage-mount-cli-tests.patch";
      url = "https://github.com/str4d/rage/commit/1b4c399d32fa66f1b93edd5e89aa698fc23d675d.patch";
      hash = "sha256-gvZSlNcttbvON47gDuIvjS68hpUd7S70xe2yfipuLCc=";
    })
  ];

  cargoHash = "sha256-4jnK6WcnDvIY0E4ttyQlbztR0b1WLqfgnJck7pOMAPc=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    installShellFiles
  ];

  preBuild = ''
    export RAGE_ASSETS_DIR="$PWD/assets"
  '';

  postInstall = ''
    installManPage assets/manpages/man1/*
    installShellCompletion \
      --bash assets/completions/*.bash \
      --fish assets/completions/*.fish \
      --zsh assets/completions/_rage assets/completions/_rage-keygen
  '';

  # https://github.com/str4d/rage/issues/671
  checkFlags = [
    "--skip=strict_encryption_rejects_classic_without_output"
    "--skip=strict_encryption_errors_do_not_leak_recipient_file_contents"
    "--skip=invalid_setting_rejected_before_output_or_input"
    "--skip=strict_decryption_names_each_new_classic_stanza_without_plaintext"
    "--skip=strict_decryption_rejects_classic_before_plaintext"
    "--skip=warning_controls_and_successful_decryption"
    "--skip=strict_decryption_ignores_unknown_stanzas_without_warning"
    "--skip=postquantum_files_do_not_warn"
    "--skip=warnings_never_replace_errors"
    "--skip=invalid_warning_setting_is_rejected_before_io"
  ];

  meta = {
    description = "Simple, secure and modern encryption tool with small explicit keys, no config options, and UNIX-style composability";
    homepage = "https://github.com/str4d/rage";
    changelog = "https://github.com/str4d/rage/blob/${finalAttrs.src.tag}/rage/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      ryantm
      anish
    ];
    mainProgram = "rage";
  };
})
