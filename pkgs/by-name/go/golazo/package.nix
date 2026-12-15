{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  gitUpdater,
  libnotify,
  makeWrapper,
}:
buildGoModule (finalAttrs: {
  pname = "golazo";
  version = "0.33.0";

  src = fetchFromGitHub {
    owner = "0xjuanma";
    repo = "golazo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8aP0cfVNC/F+DCWfilMpqRZ53TbA/juZrdRcufqWNXE=";
  };

  vendorHash = "sha256-m0h/pgcom/P6NdHvuhhiAhw1kQqV+JHM7Tb8AJ37eD8=";

  patches = [ ./0001-disable-update-flag.patch ];

  subPackages = [ "." ];

  ldflags = [
    "-X github.com/0xjuanma/golazo/cmd.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ makeWrapper ];

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/golazo \
      --prefix PATH : ${
        lib.makeBinPath [
          libnotify
        ]
      }
  '';

  __structuredAttrs = true;
  strictDeps = true;

  passthru.updateScript = gitUpdater {
    rev-prefix = "v";
  };

  meta = {
    description = "Minimal TUI app to keep up with live & recent football/soccer matches written in Go";
    homepage = "https://github.com/0xjuanma/golazo";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "golazo";
    maintainers = with lib.maintainers; [ rafaelrc ];
  };
})
