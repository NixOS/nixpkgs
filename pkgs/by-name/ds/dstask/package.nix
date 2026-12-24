{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "dstask";
  version = "1.1.0";

  nativeBuildInputs = [
    installShellFiles
  ];

  src = fetchFromGitHub {
    owner = "naggie";
    repo = "dstask";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-1r1r3c9o4q2TwPcCZL6yg0kaAcoGnE2MTJqpoSPrZXs=";
  };

  # Set vendorHash to "sha256-bGqnBBOpBl3JOMzV1zh+wpqNStFP4q+dvMdfmUFi99s=" because dstask vendors its dependencies (meaning
  # that third party dependencies are stored in the repository).
  #
  # Ref <https://github.com/NixOS/nixpkgs/pull/87383#issuecomment-633204382>
  # and <https://github.com/NixOS/nixpkgs/blob/d4226e3a4b5fcf988027147164e86665d382bbfa/pkgs/development/go-modules/generic/default.nix#L18>
  vendorHash = "sha256-bGqnBBOpBl3JOMzV1zh+wpqNStFP4q+dvMdfmUFi99s=";

  doCheck = false;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd dstask \
      --bash <($out/bin/dstask bash-completion) \
      --fish <($out/bin/dstask fish-completion) \
      --zsh <($out/bin/dstask zsh-completion)
  '';

  # The ldflags reduce the executable size by stripping some debug stuff.
  # The other variables are set so that the output of dstask version shows the
  # git ref and the release version from github.
  # Ref <https://github.com/NixOS/nixpkgs/pull/87383#discussion_r432097657>
  ldflags = [
    "-w"
    "-s"
    "-X github.com/naggie/dstask.VERSION=${finalAttrs.version}"
    "-X github.com/naggie/dstask.GIT_COMMIT=v${finalAttrs.version}"
  ];

  meta = {
    description = "Command line todo list with super-reliable git sync";
    homepage = finalAttrs.src.meta.homepage;
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      remidupre
      stianlagstad
    ];
  };
})
