{
  lib,
  stdenvNoCC,
  buildGo127Module,
  dux-qt-runtime,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  nix-update-script,
}:
buildGo127Module (finalAttrs: {
  pname = "dux-greeter";
  version = "2.2.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "duxlabs-dev";
    repo = "dux-greeter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o3S+3Av0MBvf6g1IGv64QZvFyFRRB55vqmLsSqzbgU4=";
    fetchSubmodules = true;
  };

  vendorHash = "sha256-woqG5FkLqVUeZt1dmdCAtrSf616WAaYAIsLX3meGjzc=";

  modRoot = "core";
  subPackages = [ "cmd/dms-greeter" ];

  tags = [ "withshell" ];

  # Bakes the QML UI into the binary
  preBuild = ''
    make QTRUNTIME=0 sync-shell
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
    ${dux-qt-runtime.wrapDuxApp { program = "dms-greeter"; }}
  ''
  + lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
    installShellCompletion --cmd dms-greeter \
      --bash <($out/bin/dms-greeter completion bash) \
      --fish <($out/bin/dms-greeter completion fish) \
      --zsh <($out/bin/dms-greeter completion zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Greetd-based greeter from Dux Labs";
    homepage = "https://github.com/duxlabs-dev/dux-greeter";
    changelog = "https://github.com/duxlabs-dev/dux-greeter/releases/tag/v${finalAttrs.version}";
    platforms = lib.platforms.linux;
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ johnrtitor ];
    teams = [ lib.teams.duxlabs ];
    mainProgram = "dms-greeter";
  };
})
