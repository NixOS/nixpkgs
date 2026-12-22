{
  lib,
  stdenv,
  buildGoModule,
  installShellFiles,
  fetchFromGitHub,
  ffmpeg,
  makeBinaryWrapper,
}:

buildGoModule (finalAttrs: {
  pname = "vhs";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "charmbracelet";
    repo = "vhs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dhI6QrID99p6kF36yeG2dcM3MRxm2+m84vAOJdstSB0=";
  };

  vendorHash = "sha256-Itk2d38NGfhsmO3sw+dNeVOSrPY4FfBa2JJk57KnrnQ=";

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
      lib.makeBinPath [
        ffmpeg
      ]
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

  __structuredAttrs = true;

  meta = {
    description = "Tool for generating terminal GIFs with code";
    mainProgram = "vhs";
    homepage = "https://github.com/charmbracelet/vhs";
    changelog = "https://github.com/charmbracelet/vhs/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      evanwporter
    ];
  };
})
