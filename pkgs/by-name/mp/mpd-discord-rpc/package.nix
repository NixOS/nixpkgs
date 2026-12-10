{
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  openssl,
  lib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mpd-discord-rpc";
  version = "1.11.0";

  src = fetchFromGitHub {
    owner = "JakeStanger";
    repo = "mpd-discord-rpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vP6d5HxlfLSIobWm7h34ttHjzpx+UZKE6Iyj9QfTRl0=";
  };

  cargoHash = "sha256-Pw/Y3STSzOtgWYu1OnmdV2Ybxl1WuIwqfGKbmRruR7w=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Displays your MPD status in Discord using Rich Presence";

    longDescription = ''
      Rust application which displays your currently playing song/album/artist
      from MPD in Discord using Rich Presence.
    '';

    homepage = "https://github.com/JakeStanger/mpd-discord-rpc";
    changelog = finalAttrs.meta.homepage + "/blob/${finalAttrs.src.tag}/CHANGELOG.md";

    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.mikaeladev ];
    mainProgram = "mpd-discord-rpc";
  };
})
