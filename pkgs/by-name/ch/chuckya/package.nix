{
  lib,
  fetchFromGitHub,
  applyPatches,
  mastodon,

  patches ? [ ],
  gemset ? ./gemset.nix,
  yarnMissingHashes ? ./missing-hashes.json,
  yarnHash ? "sha256-SSSrrjCoDJBJofAID5qPdIIpaQxSWH/OELp1OCX31uE=",
}:

let
  src = fetchFromGitHub {
    owner = "TheEssem";
    repo = "mastodon";
    rev = "2ec059d357179b74fc33c563a35d0167f1740f7f";
    hash = "sha256-mBhUDl1uc8ZEYvNXJ4yiGSMgYrbe/PC1lIMTtkg9MUc=";
  };
in

(mastodon.override {
  pname = "chuckya";
  version = "0-unstable-2026-12-18";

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
