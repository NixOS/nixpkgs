{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "reticulum-group-chat";
  version = "1.20.0";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "thatSFguy";
    repo = "reticulum-group-chat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+VVrREQzPQM/ygKi2v7UHZ0DnS1Uk0kI5Aa3kAfETos=";
  };

  vendorHash = "sha256-49NTB1J36xbSEk4tjz8QYpSeAHuG2tDAHxc5m4VeBjw=";

  ldflags = [ "-s" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Pure-Go LXMF group-chat hub for the Reticulum network — a single static binary that relays many-to-many encrypted text chat over LoRa, TCP/IP, and mixed meshes. No Python, no third-party RNS library";
    homepage = "https://github.com/thatSFguy/reticulum-group-chat";
    changelog = "https://github.com/thatSFguy/reticulum-group-chat/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "fwdsvc";
  };
})
