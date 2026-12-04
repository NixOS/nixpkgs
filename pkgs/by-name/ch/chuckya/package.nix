{
  lib,
  fetchFromGitHub,
  applyPatches,
  mastodon,

  patches ? [ ],
  gemset ? ./gemset.nix,
  yarnMissingHashes ? ./missing-hashes.json,
  yarnHash ? "sha256-9gHfbjasIpXiOr7lbRV7Na7cu2mDXUXvkV6rTljTAvM=",
}:

let
  src = fetchFromGitHub {
    owner = "TheEssem";
    repo = "mastodon";
    rev = "0f64da10b804791bf31774201def12f684803040";
    hash = "sha256-NeoBINP7LjPICutrg+BkV8/bfotwJKP2OjYENNzE8NU=";
  };
in

(mastodon.override {
  pname = "chuckya";
  version = "0-unstable-2026-11-19";

  srcOverride = applyPatches { inherit src patches; };

  inherit gemset yarnMissingHashes yarnHash;
}).overrideAttrs
  {
    passthru = {
      updateScript = ./update.sh;

      # needed for nix-update
      inherit src;
    };

    meta = {
      description = "Close-to-upstream soft fork of Mastodon Glitch Edition";
      homepage = "https://github.com/TheEssem/mastodon";
      license = lib.licenses.agpl3Plus;
      maintainers = with lib.maintainers; [ defelo ];
    };
  }
