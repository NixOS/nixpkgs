{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:
rustPlatform.buildRustPackage rec {
  pname = "re-plistbuddy";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "viraptor";
    repo = "re-plistbuddy";
    tag = version;
    hash = "sha256-14fTq2hN00zazLs7KdT0h5dXk3UTZj2LM7SMddPWmco=";
  };

  cargoHash = "sha256-y3hCyHhrJ+OrAinRLP9J75GNQMsG+CCfXsHVLcCa9Xg=";

  meta = {
    description = "Open reimplementation of Apple's PlistBuddy and plutil";
    homepage = "https://github.com/viraptor/re-plistbuddy";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ viraptor ];
    platforms = lib.platforms.darwin;
  };
}
