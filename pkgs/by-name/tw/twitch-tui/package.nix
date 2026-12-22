{
  lib,
  fetchFromGitHub,
  rustPackages_1_100,
  nix-update-script,
  pkg-config,
  openssl,
}:

# Requires Rust 1.100, switch back to rustPlatform when it is the default
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "twitch-tui";
  version = "3.0.3";

  src = fetchFromGitHub {
    owner = "Xithrius";
    repo = "twitch-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+wejhvBvuBwaxnOqy6Bk9E37L894UmoHHnUBplg74AQ=";
  };

  cargoHash = "sha256-xVcySDXVdXSffysVJr5e+7bm3uaeWM/rKYRQSF+eg2g=";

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
