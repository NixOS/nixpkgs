{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  installShellFiles,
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
    installShellFiles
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

    installShellCompletion --cmd drift \
      --bash <($out/bin/drift --completions bash) \
      --zsh <($out/bin/drift --completions zsh) \
      --fish <($out/bin/drift --completions fish) \
      --powershell <($out/bin/drift --completions powershell)
  '';

  dontUseCargoParallelTests = true;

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
