{
  lib,
  stdenv,
  buildGoModule,
  installShellFiles,
  fetchFromGitHub,
  ffmpeg,
  ttyd,
  chromium,
  makeBinaryWrapper,
}:

buildGoModule (finalAttrs: {
  pname = "vhs";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "charmbracelet";
    repo = "vhs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FWep70PjlYVqNIOEU2wrw6/Qgmi0xOCAs2rbY1gaY5Q=";
  };

  vendorHash = "sha256-Sq5R+z4DyMiyIzb6+7IEq2F5DIvmVSJj2NpqIgQeHhE=";

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
  ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.Version=${finalAttrs.version}"
  ];

  postInstall = ''
    wrapProgram $out/bin/vhs --prefix PATH : ${
      lib.makeBinPath (
        [
          ffmpeg
          ttyd
        ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [ chromium ]
      )
    }
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    $out/bin/vhs man > vhs.1
    installManPage vhs.1
    installShellCompletion --cmd vhs \
      --bash <($out/bin/vhs completion bash) \
      --fish <($out/bin/vhs completion fish) \
      --zsh <($out/bin/vhs completion zsh)
  '';

  meta = {
    description = "Tool for generating terminal GIFs with code";
    mainProgram = "vhs";
    homepage = "https://github.com/charmbracelet/vhs";
    changelog = "https://github.com/charmbracelet/vhs/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
