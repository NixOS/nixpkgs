{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  fetchurl,
  installShellFiles,
  git,
  stdenv,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

let
  # Entire requires Go 1.27.5 or newer.
  buildGoModule = buildGo127Module.override (
    { go, ... }:
    lib.optionalAttrs (lib.versionOlder go.version "1.27.5") {
      go = go.overrideAttrs (
        finalAttrs: _: {
          version = "1.27.5";
          src = fetchurl {
            url = "https://go.dev/dl/go${finalAttrs.version}.src.tar.gz";
            hash = "sha256-cri6xmlmaxpycG8HA7q/iTbzFhg6/UzcR5rbKlmzR3k=";
          };
        }
      );
    }
  );
in
buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "entire";
  version = "0.13.7";

  src = fetchFromGitHub {
    owner = "entireio";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EkhD+vXPY2zzaBk6DMuhOrT9xSL41egYYHD0XRMMop4=";
  };

  vendorHash = "sha256-3ZK6+QVRwDMqW+0a9YFsxbNDYay3zRJ7o7hXE9MjYgs=";

  subPackages = [
    "cmd/entire"
    "cmd/git-remote-entire"
  ];

  ldflags = [
    "-s"
    "-X=github.com/entireio/cli/cmd/entire/cli/versioninfo.Version=${finalAttrs.version}"
    "-X=github.com/entireio/cli/cmd/entire/cli/versioninfo.Commit=${finalAttrs.src.rev}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  nativeCheckInputs = [
    git
    writableTmpDirAsHomeHook
  ];

  # git-remote-entire tests bind localhost via httptest
  __darwinAllowLocalNetworking = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd entire \
      --bash <($out/bin/entire completion bash) \
      --fish <($out/bin/entire completion fish) \
      --zsh <($out/bin/entire completion zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool that captures AI agent sessions alongside git commits";
    longDescription = ''
      Entire hooks into your git workflow to capture AI agent sessions on every
      push. Sessions are indexed alongside commits, creating a searchable record
      of how code was written in your repo.
    '';
    homepage = "https://github.com/entireio/cli";
    changelog = "https://github.com/entireio/cli/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      iamanaws
      sheeeng
      squishykid
      toothbrush
    ];
    mainProgram = "entire";
  };
})
