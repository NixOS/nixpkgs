{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gronx";
  version = "0.4.4";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "GabrielMatozo";
    repo = "gronx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qkXzzd2Bz6bz45BAzJzsqbf5OIaWAHy83excWoojS98=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  buildFeatures = [
    "completions"
    "man"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    installShellCompletion --bash completions/gronx.bash
    installShellCompletion --zsh completions/_gronx
    installShellCompletion --fish completions/gronx.fish
    installManPage man/gronx.1
    for script in gronx-to-csv gronx-to-yaml gronx-to-toml \
      gronx-diff gronx-validate gronx-jq; do
      install -Dm755 "scripts/$script" "$out/bin/$script"
    done
  '';

  meta = {
    description = "Rust port of gron: make JSON greppable";
    homepage = "https://github.com/GabrielMatozo/gronx";
    changelog = "https://github.com/GabrielMatozo/gronx/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ GabrielMatozo ];
    mainProgram = "gronx";
    platforms = lib.platforms.unix;
  };
})
