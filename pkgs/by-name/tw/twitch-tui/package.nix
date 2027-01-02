{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  pkg-config,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "twitch-tui";
  version = "3.0.4";

  src = fetchFromGitHub {
    owner = "Xithrius";
    repo = "twitch-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BlX9vTstfJmTJBQkQUkcXb3sht5qodv9d/sCTV+KW88=";
  };

  cargoHash = "sha256-fFCsTkHu2qbOIB1m9fS71/M+VcaDMPR2ie/T7oMf6uU=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  __structuredAttrs = true;
  strictDeps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Twitch chat in the terminal";
    homepage = "https://github.com/Xithrius/twitch-tui";
    changelog = "https://github.com/Xithrius/twitch-tui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.lordmzte ];
    mainProgram = "twt";
  };
})
