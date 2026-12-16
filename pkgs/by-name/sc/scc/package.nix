{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
}:
buildGoModule (finalAttrs: {
  pname = "scc";
  version = "4.1.0";

  src = fetchFromGitHub {
    owner = "boyter";
    repo = "scc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Kpf0wvCreK+IrfnV79wBP8feu0EG0rvuQQ6P0sLDsQg=";
  };

  vendorHash = null;

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd scc \
      --bash <($out/bin/scc completion bash) \
      --fish <($out/bin/scc completion fish) \
      --zsh <($out/bin/scc completion zsh)
  '';

  # scc has a scripts/ sub-package that's for testing.
  excludedPackages = [ "scripts" ];

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/boyter/scc";
    description = "Very fast accurate code counter with complexity calculations and COCOMO estimates written in pure Go";
    maintainers = with lib.maintainers; [
      sigma
    ];
    license = with lib.licenses; [
      mit
    ];
  };
})
