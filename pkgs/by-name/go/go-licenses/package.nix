{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "go-licenses";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "google";
    repo = "go-licenses";
    tag = "v${finalAttrs.version}";
    hash = "sha256-byKuUf8XMyXjAHZUANaBVAc6c2Jz9mEEdRxAy69P2QM=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  vendorHash = "sha256-AYbx/DmYnbjJ2iqx34t/dUsthTjJ+YDvfxxCl/cJenI=";

  nativeBuildInputs = [
    installShellFiles
  ];

  subPackages = [ "." ];

  allowGoReference = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd go-licenses \
      --bash <("$out/bin/go-licenses" completion bash) \
      --fish <("$out/bin/go-licenses" completion fish) \
      --zsh  <("$out/bin/go-licenses" completion zsh)
  '';

  # Tests require internet connection
  doCheck = false;

  meta = {
    changelog = "https://github.com/google/go-licenses/releases/tag/v${finalAttrs.version}";
    description = "Reports on the licenses used by a Go package and its dependencies";
    mainProgram = "go-licenses";
    homepage = "https://github.com/google/go-licenses";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ Luflosi ];
  };
})
