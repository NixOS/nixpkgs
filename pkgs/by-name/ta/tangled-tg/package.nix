{
  lib,
  buildGoModule,
  fetchFromTangled,
  installShellFiles,
  makeWrapper,
  git,
  openssh,
  stdenv,
  withMcp ? false,
  ...
}:
buildGoModule (finalAttrs: {
  pname = "tangled-tg";
  version = "0.14.0";

  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:g5uweck3xar3m745g43giuhr";
    rev = "v${finalAttrs.version}";
    hash = "sha256-O4f8CkYTJ/mDYt/WKeFqS8Yzi6qmGijWc88XWIt7AFw=";
  };

  vendorHash = "sha256-J6cQXYq2vsbjd1yrlFV4bdW6aEE9henQCnOWSD4pcH4=";
  subPackages = [ "cmd/tg" ] ++ lib.optionals withMcp [ "cmd/tgmcp" ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];
  nativeCheckInputs = [
    git
    openssh
  ];

  postInstall =
    lib.concatMapStrings (bin: ''
      wrapProgram "$out/bin/${bin}" --prefix PATH : ${
        lib.makeBinPath [
          git
          openssh
        ]
      }
    '') ([ "tg" ] ++ lib.optionals withMcp [ "tgmcp" ])
    + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      manPageDir=$(mktemp -d)
      $out/bin/tg man "$manPageDir"
      installManPage "$manPageDir"/*
      installShellCompletion --cmd tg \
        --bash <($out/bin/tg completion bash) \
        --fish <($out/bin/tg completion fish) \
        --zsh <($out/bin/tg completion zsh)
    '';

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description =
      if withMcp then "Terminal client and MCP server for Tangled" else "Terminal client for Tangled";
    homepage = "https://tangled.org/aly.gg/tg";
    changelog = "https://tangled.org/aly.gg/tg/tags/${finalAttrs.src.rev}";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
    mainProgram = "tg";
    maintainers = with lib.maintainers; [ yarn ];
  };
})
