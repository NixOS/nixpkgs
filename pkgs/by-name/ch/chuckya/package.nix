{
  lib,
  fetchFromGitHub,
  applyPatches,
  mastodon,

  patches ? [ ],
  gemset ? ./gemset.nix,
  yarnMissingHashes ? ./missing-hashes.json,
  yarnHash ? "sha256-+03fWOVOFftR8PXwPwlXsXawvkVzI9sDLBZ4E5EIGfc=",
}:

let
  src = fetchFromGitHub {
    owner = "TheEssem";
    repo = "mastodon";
    rev = "e649e0580b0af64d224fcdf6ccc416d6a3dfeb2a";
    hash = "sha256-i2itvP1cyV5oqffpS1BuVscEsFZv5TtU+0WsAohEGEw=";
  };
in

(mastodon.override {
  pname = "chuckya";
  version = "0-unstable-2026-12-02";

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
