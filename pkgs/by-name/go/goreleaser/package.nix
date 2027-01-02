{
  stdenv,
  lib,
  buildGo127Module,
  fetchFromGitHub,
  installShellFiles,
  buildPackages,
  testers,
  goreleaser,
  nix-update-script,
}:
buildGo127Module (finalAttrs: {
  pname = "goreleaser";
  version = "2.20.7";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "goreleaser";
    repo = "goreleaser";
    rev = "v${finalAttrs.version}";
    hash = "sha256-3TVXhlR0TOHo1KjT4Z+ZgWdE8ozufK0JHLY3I7Kjz9Y=";
  };

  vendorHash = "sha256-rN8lZLihyjDQkfgtaZrQzYBvGGs8KcHsJEmMxW4hDd0=";

  overrideModAttrs = {
    postBuild = ''
      substituteInPlace vendor/github.com/muesli/mango/mango.go \
        --replace-fail "time.Now()" "time.Date(1970, 1, 1, 0, 0, 0, 0, time.UTC)"
    '';
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
    "-X main.builtBy=nixpkgs"
  ];

  subPackages = [
    "."
  ];

  # tests expect the source files to be a build repo
  doCheck = false;

  nativeBuildInputs = [ installShellFiles ];

  postInstall =
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      ${emulator} $out/bin/goreleaser man > goreleaser.1
      installManPage ./goreleaser.1
      installShellCompletion --cmd goreleaser \
        --bash <(${emulator} $out/bin/goreleaser completion bash) \
        --fish <(${emulator} $out/bin/goreleaser completion fish) \
        --zsh  <(${emulator} $out/bin/goreleaser completion zsh)
    '';

  passthru = {
    tests.version = testers.testVersion {
      package = goreleaser;
      command = "goreleaser -v";
      inherit (finalAttrs) version;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Deliver Go binaries as fast and easily as possible";
    homepage = "https://goreleaser.com";
    maintainers = with lib.maintainers; [
      sarcasticadmin
      techknowlogick
      caarlos0
      anthr76
      ddymko
    ];
    license = lib.licenses.mit;
    mainProgram = "goreleaser";
  };
})
