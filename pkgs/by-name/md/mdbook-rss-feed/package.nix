{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  withAtom ? false,
  withJsonFeed ? false,
}:

let
  buildFeatures = lib.optional withAtom "atom" ++ lib.optional withJsonFeed "json-feed";
  hasOptionalFeatures = buildFeatures != [ ];
  withOptionalFeatures = lib.optionalString hasOptionalFeatures " with ${lib.strings.concatStringsSep " and " buildFeatures} features";
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mdbook-rss-feed";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.0.0";
=======
<<<<<<< HEAD
  version = "3.0.0";
=======
  version = "3.0.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.0.1";
=======
  version = "3.0.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "saylesss88";
    repo = "mdbook-rss-feed";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-fE7yd53pmaloOEcpCGnsHhBfosAnvU6GcMs94DY1rRo=";
  };

  cargoHash = "sha256-n+E8vrOiz3p7r7X1aJBOHKD0ZxQwWiAhSZIuzg5b9GE=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-6191+j+TNM57drzFVs/fI0oqvpMmXuSyyNszxPXZJv8=";
  };

  cargoHash = "sha256-obVfp+GQQKbK9k6XABOXLzvJCe9pAxumM6FYZY+jb5I=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-fE7yd53pmaloOEcpCGnsHhBfosAnvU6GcMs94DY1rRo=";
  };

  cargoHash = "sha256-n+E8vrOiz3p7r7X1aJBOHKD0ZxQwWiAhSZIuzg5b9GE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  inherit buildFeatures;

  passthru.updateScript = nix-update-script { };

  meta = {
    description =
      "mdBook preprocessor that generates a full-content RSS 2.0 feed" + withOptionalFeatures;
    homepage = "https://github.com/saylesss88/mdbook-rss-feed";
    changelog = "https://github.com/saylesss88/mdbook-rss-feed/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      matthiasbeyer
      saylesss88
      pinage404
    ];
    mainProgram = "mdbook-rss-feed";
  };
})
