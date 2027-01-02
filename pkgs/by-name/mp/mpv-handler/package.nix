{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  mpv,
  yt-dlp,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mpv-handler";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "akiirui";
    repo = "mpv-handler";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XlrHMAvckSO1Zh7Q3gJt+XK5C9IgAbc/Wksbwxj3Amg=";
  };

  cargoHash = "sha256-PAMMjX6MTcM4kIKWc6W3R1XCBB82lZQRfjvLwYb/mKg=";

  passthru.updateScript = nix-update-script { };

  nativeBuildInputs = [ makeBinaryWrapper ];

  postInstall = ''
    install -Dm644 share/linux/mpv-handler.desktop -t $out/share/applications/
    install -Dm644 share/linux/mpv-handler-debug.desktop -t $out/share/applications/
    install -Dm644 share/linux/config.toml -t $out/share/doc/mpv-handler/

    wrapProgram $out/bin/mpv-handler \
      --suffix PATH : ${
        lib.makeBinPath [
          mpv
          yt-dlp
        ]
      }
  '';

  meta = {
    description = "Play website videos and songs with mpv & yt-dlp";
    homepage = "https://github.com/akiirui/mpv-handler";
    changelog = "https://github.com/akiirui/mpv-handler/releases/tag/v${finalAttrs.version}";
    mainProgram = "mpv-handler";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ lonerOrz ];
    platforms = lib.platforms.linux;
  };
})
