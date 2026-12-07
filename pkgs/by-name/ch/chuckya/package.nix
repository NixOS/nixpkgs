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
    rev = "61828a5da22bddfeaab0f70612544323946a9c56";
    hash = "sha256-MjXD1DheYgeneh/XHCVlQ9ea0wjhe3+I/zvLePN4C3k=";
  };
in

(mastodon.override {
  pname = "chuckya";
  version = "0-unstable-2026-12-07";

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
