{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:
rustPlatform.buildRustPackage rec {
  pname = "re-plistbuddy";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "viraptor";
    repo = "re-plistbuddy";
    tag = version;
    hash = "sha256-Iumrj0JLpdrS3cg3jAj/Wrbx7PthlCnTuRMYsYdywyw=";
  };

  patches = [
    # Rust 1.100 changed the layout of `target`, which the integration tests depend on.
    # Upstream PR: https://github.com/viraptor/re-plistbuddy/pull/1
    ./0001-Support-build-dir-v2-by-removing-hard-coded-assumpti.patch
  ];

  cargoHash = "sha256-RyHM6CMxdhDJrg6mGt8jQCDLVjt0BiLYswelOHoellw=";

  meta = {
    description = "Open reimplementation of Apple's PlistBuddy and plutil";
    homepage = "https://github.com/viraptor/re-plistbuddy";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ viraptor ];
    platforms = lib.platforms.darwin;
  };
}
