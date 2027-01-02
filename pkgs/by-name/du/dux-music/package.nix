{
  lib,
  stdenv,
  buildGo127Module,
  cast-helper,
  dux-qt-runtime,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  nix-update-script,
  deno,
  ffmpeg-headless,
  mpv,
  pipewire,
  qt6,
  wireplumber,
  xdg-utils,
  yt-dlp,
  withCast ? true,
}:

buildGo127Module (finalAttrs: {
  pname = "dux-music";
  version = "0.2.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "duxlabs-dev";
    repo = "dux-music";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-SVQ4pVlGtZZD8xsuNJaK4KU/+4rKFyLRBNuRJGU2KeQ=";
  };

  modRoot = "core";
  vendorHash = "sha256-AdVx7NuabRZb17uH2CdEGXjlBk4rsjMTh0hCDAMxxPc=";

  subPackages = [ "cmd/dmusic" ];

  tags = [ "withshell" ];

  postPatch = ''
    make -C core QTRUNTIME=0 sync-shell
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  postInstall = ''
    ${dux-qt-runtime.wrapDuxApp {
      program = "dmusic";
      extraQtPackages = [ qt6.qtimageformats ];
      extraArgs = ''
        --prefix PATH : ${
          lib.makeBinPath (
            [
              deno
              ffmpeg-headless
              mpv
              pipewire
              wireplumber
              xdg-utils
              yt-dlp
            ]
            ++ lib.optional withCast cast-helper
          )
        }
      '';
    }}

    install -Dm644 $src/assets/dev.duxlabs.music.desktop \
      $out/share/applications/dev.duxlabs.music.desktop
    substituteInPlace $out/share/applications/dev.duxlabs.music.desktop \
      --replace-fail 'Exec=dmusic ' "Exec=$out/bin/dmusic "
    install -Dm644 $src/assets/dev.duxlabs.music.svg \
      $out/share/icons/hicolor/scalable/apps/dev.duxlabs.music.svg
    install -Dm644 $src/assets/dev.duxlabs.music.metainfo.xml \
      $out/share/metainfo/dev.duxlabs.music.metainfo.xml
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd dmusic \
      --bash <($out/bin/dmusic completion bash) \
      --fish <($out/bin/dmusic completion fish) \
      --zsh <($out/bin/dmusic completion zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Music player for local files, Subsonic, Jellyfin and YouTube Music";
    homepage = "https://github.com/duxlabs-dev/dux-music";
    changelog = "https://github.com/duxlabs-dev/dux-music/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    teams = [ lib.teams.duxlabs ];
    mainProgram = "dmusic";
    platforms = lib.platforms.linux;
  };
})
