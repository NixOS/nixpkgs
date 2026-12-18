{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  pkg-config,
  aws-lc,
  mpv,
  yt-dlp,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "driftmusic";
  version = "1.8.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "drift-hq";
    repo = "drift";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qmtLlb+4If/+UzHEKYoF3OvylyNonwTHnC039Q6ZHwI=";
  };

  cargoHash = "sha256-z76gEWz1oFeQ7YSnhl6DJuSRSx90IAsY+nUGgmVZgKQ=";

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  postInstall = ''
    wrapProgram $out/bin/drift \
      --prefix PATH : ${
        lib.makeBinPath [
          mpv
          yt-dlp
        ]
      }
  '';

  meta = {
    description = "Music streaming client for YouTube Music with Vim keybinds";
    homepage = "https://github.com/drift-hq/drift";
    changelog = "https://github.com/drift-hq/drift/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    mainProgram = "drift";
    maintainers = with lib.maintainers; [ socat ];
    platforms = lib.platforms.linux;
  };
})
