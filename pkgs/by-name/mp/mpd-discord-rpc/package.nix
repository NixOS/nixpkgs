{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mpd-discord-rpc";
  version = "1.12.0";

  src = fetchFromGitHub {
    owner = "JakeStanger";
    repo = "mpd-discord-rpc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-/F5r+v7t2eKjWjjLjywJjD9ZquQgmtpRjBJ8EhHpg0s=";
  };

  cargoHash = "sha256-Qq0G8EXwplimv7ofO62/Yu62JoV6NAqCXR7YQIS3Xw8=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rust application which displays your currently playing song / album / artist from MPD in Discord using Rich Presence";
    homepage = "https://github.com/JakeStanger/mpd-discord-rpc/";
    changelog = "https://github.com/JakeStanger/mpd-discord-rpc/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      fazzi
      jakestanger
    ];
    mainProgram = "mpd-discord-rpc";
  };
})
