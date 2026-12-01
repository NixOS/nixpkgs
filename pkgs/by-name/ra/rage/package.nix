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
