{
  lib,
  fetchFromGitHub,
  libgit2,
  nix-update-script,
  openssl,
  pkg-config,
  rustPlatform,
  zlib,
}:

rustPlatform.buildRustPackage {
  pname = "flake-input-linter";
  version = "0.3.0-unstable-2026-08-24";

  src = fetchFromGitHub {
    owner = "NotAShelf";
    repo = "flint";
    rev = "f7068f0dd680a03a2e582e41f84edc209953bf6f";
    hash = "sha256-EWF7m/owKIFCafcx9CHOHFg1cmzNoqGHW4O44Fpgpd8=";
  };

  cargoHash = "sha256-J542iH7iG2Vr32a6Om1aYu3bXsNFkdjrGuMwRU3H8dI=";

  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libgit2
    openssl
    zlib
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version"
      "branch"
      # nix-update picks the highest tag, but the v2.0.0 tag predates the
      # actual latest release. Drop this once a release above 2.0.0 exists.
      "--version-regex"
      "(?!v2\\.0\\.0)(.*)"
    ];
  };

  meta = {
    description = "Linter that finds duplicate and outdated inputs in flake.lock files";
    homepage = "https://github.com/NotAShelf/flint";
    license = lib.licenses.mpl20;
    mainProgram = "flint";
    maintainers = with lib.maintainers; [ ilkecan ];
  };
}
