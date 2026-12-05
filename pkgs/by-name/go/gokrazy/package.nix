{
  lib,
  buildGoModule,
  fetchFromGitHub,
  generateShellCompletions,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "gokrazy";
  version = "0-unstable-2026-11-28";

  src = fetchFromGitHub {
    owner = "gokrazy";
    repo = "tools";
    rev = "b4ef2ac2af212632a9e6ca98f81802a346fd6f11";
    hash = "sha256-XA9kMdfX1YRnXRQa2OgckUFuBVeKea+L55PE1GHbZM8=";
  };

  vendorHash = "sha256-ybPt8ZhbBQ/MGVUc/gnwCEeD0UW4DiXj6LOw5WKprjc=";

  ldflags = [
    "-s"
    "-w"
    "-X=main.Version=${finalAttrs.version}"
  ];

  subPackages = [ "cmd/gok" ];

  nativeBuildInputs = [ generateShellCompletions ];
  generateShellCompletionsArgs = [
    "completion"
    "{shell}"
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Turn your Go program(s) into an appliance running on the Raspberry Pi 3, Pi 4, Pi 5, Pi Zero 2 W, or amd64 PCs";
    homepage = "https://github.com/gokrazy/gokrazy";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      shayne
      slashformotion
    ];
    mainProgram = "gok";
  };
})
