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
  version = "1.12.0";

  src = fetchFromGitHub {
    owner = "JakeStanger";
    repo = "mpd-discord-rpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/F5r+v7t2eKjWjjLjywJjD9ZquQgmtpRjBJ8EhHpg0s=";
  };

  cargoHash = "sha256-Qq0G8EXwplimv7ofO62/Yu62JoV6NAqCXR7YQIS3Xw8=";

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
