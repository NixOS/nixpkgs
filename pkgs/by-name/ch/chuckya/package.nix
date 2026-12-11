{
  lib,
  fetchFromGitHub,
  applyPatches,
  mastodon,

  patches ? [ ],
  gemset ? ./gemset.nix,
  yarnMissingHashes ? ./missing-hashes.json,
  yarnHash ? "sha256-8VDd2oqDdC2ElOHbUKvIyBgMtR2CtvEhhbAy5oioEi4=",
}:

let
  src = fetchFromGitHub {
    owner = "TheEssem";
    repo = "mastodon";
    rev = "c13f19b9e197a8227fe8f323878af28073e0f353";
    hash = "sha256-xBrSS1fruccud4ygFB/2Lel6w4aP4EE0YQMWuOLQmHs=";
  };
in

(mastodon.override {
  pname = "chuckya";
  version = "0-unstable-2026-12-08";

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
