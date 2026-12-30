{
  lib,
  stdenv,
  go,
  buildGoLatestModule,
  fetchFromGitHub,
  nix-update-script,
  installShellFiles,
  testers,
  updatecli,
}:

buildGoLatestModule (finalAttrs: {
  pname = "updatecli";
  version = "0.126.0";

  src = fetchFromGitHub {
    owner = "updatecli";
    repo = "updatecli";
    rev = "v${finalAttrs.version}";
    hash = "sha256-U+ud63358XF0tPI4mJE6MknFrJzDK9M7DPmgySrkkOM=";
  };

  proxyVendor = true;
  vendorHash = "sha256-h5CIJXYhHOKJRzKIR1oE8m9m9C8NevkQDxjnZJ5nHaI=";

  # tests require network access
  doCheck = false;

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/updatecli/updatecli/pkg/core/version.BuildTime=unknown"
    ''-X "github.com/updatecli/updatecli/pkg/core/version.GoVersion=go version go${lib.getVersion go}"''
    "-X github.com/updatecli/updatecli/pkg/core/version.Version=${finalAttrs.version}"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = updatecli;
      command = "updatecli version";
    };
  };

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd updatecli \
      --bash <($out/bin/updatecli completion bash) \
      --fish <($out/bin/updatecli completion fish) \
      --zsh <($out/bin/updatecli completion zsh)

    # mango embeds the current date in the man page header and ignores
    # SOURCE_DATE_EPOCH: https://github.com/muesli/mango/issues/16
    $out/bin/updatecli man \
      | sed -E '0,/^\.TH/ s/"[0-9]{4}-[0-9]{2}-[0-9]{2}"/"'"$(date -u -d @$SOURCE_DATE_EPOCH +%F)"'"/' \
      > updatecli.1
    installManPage updatecli.1
  '';

  __structuredAttrs = true;

  meta = {
    description = "Declarative Dependency Management tool";
    longDescription = ''
      Updatecli is a command-line tool used to define and apply update strategies.
    '';
    homepage = "https://www.updatecli.io";
    changelog = "https://github.com/updatecli/updatecli/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.asl20;
    mainProgram = "updatecli";
    maintainers = with lib.maintainers; [
      croissong
      lpostula
      lunkentuss
    ];
  };
})
