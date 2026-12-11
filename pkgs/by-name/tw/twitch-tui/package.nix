{
  lib,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
  rustPlatform,
=======
<<<<<<< HEAD
  rustPlatform,
=======
  rustPackages_1_100,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  rustPackages_1_100,
=======
  rustPlatform,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nix-update-script,
  pkg-config,
  openssl,
}:

<<<<<<< HEAD
<<<<<<< HEAD
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "twitch-tui";
  version = "3.0.0";
=======
<<<<<<< HEAD
<<<<<<< HEAD
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "twitch-tui";
  version = "3.0.0";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
# Requires Rust 1.100, switch back to rustPlatform when it is the default
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "twitch-tui";
  version = "3.0.3";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "twitch-tui";
  version = "3.0.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Xithrius";
    repo = "twitch-tui";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-xPCv+69e9JIPl7K59r8PfGeuqqJcwO4ZXXHNuWMc/FA=";
  };

  cargoHash = "sha256-kUAv0+BpC3l2Z8Tos/X7bysrjoqXODBPdJ9fz6Wocx4=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-+wejhvBvuBwaxnOqy6Bk9E37L894UmoHHnUBplg74AQ=";
  };

  cargoHash = "sha256-xVcySDXVdXSffysVJr5e+7bm3uaeWM/rKYRQSF+eg2g=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-xPCv+69e9JIPl7K59r8PfGeuqqJcwO4ZXXHNuWMc/FA=";
  };

  cargoHash = "sha256-kUAv0+BpC3l2Z8Tos/X7bysrjoqXODBPdJ9fz6Wocx4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
