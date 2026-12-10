{
  stdenv,
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  buildPackages,
  fetchpatch2,
}:

buildGoModule (finalAttrs: {
  pname = "nfpm";
  version = "2.49.0";

  src = fetchFromGitHub {
    owner = "goreleaser";
    repo = "nfpm";
    rev = "v${finalAttrs.version}";
    hash = "sha256-1gp6OfFe3wxuZD1NgDTJnoAktfIX/ohMJ8u+gOTL9T8=";
  };

  vendorHash = "sha256-WgRhuAUXEwjOKlfjUQTIch+UJQ/bXS8rvXrA5eL3O28=";

  overrideModAttrs = {
    postBuild = ''
      patch -p1 < ${
        fetchpatch2 {
          url = "https://github.com/c-tonneslan/mango/commit/ed7b1494e457c0c5e3d99e0630b519b42d6a45dd.patch?full_index=1";
          name = "mango-use-SOURCE_DATE_EPOCH.patch";
          hash = "sha256-CwhfwXaw7LYxEPh4VNs+6Qm8CV1JLKKIwbAOdsYo+xI=";
          extraPrefix = "vendor/github.com/muesli/mango/";
          stripLen = 1;
        }
      }
    '';
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall =
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      ${emulator} $out/bin/nfpm man > nfpm.1
      installManPage ./nfpm.1
      installShellCompletion --cmd nfpm \
        --bash <(${emulator} $out/bin/nfpm completion bash) \
        --fish <(${emulator} $out/bin/nfpm completion fish) \
        --zsh  <(${emulator} $out/bin/nfpm completion zsh)
    '';

  __structuredAttrs = true;

  meta = {
    description = "Simple deb and rpm packager written in Go";
    homepage = "https://github.com/goreleaser/nfpm";
    changelog = "https://github.com/goreleaser/nfpm/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      techknowlogick
      caarlos0
    ];
    license = lib.licenses.mit;
    mainProgram = "nfpm";
  };
})
