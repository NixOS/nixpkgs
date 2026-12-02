{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "trzsz-ssh";
  version = "0.1.28";

  src = fetchFromGitHub {
    owner = "trzsz";
    repo = "trzsz-ssh";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P4xVb0LTluIPwDckl+IZpEQkra/2Jy7GheX6vlSuFTs=";
  };

  vendorHash = "sha256-UFM3mkRLni0lDM/XGap8aOIIV1V8fYVVyQ4Au8zFPPs=";

  ldflags = [
    "-s"
    "-w"
  ];

  # Allow tests to bind to localhost in the Darwin sandbox
  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Highly OpenSSH-compatible client with extended features";
    homepage = "https://trzsz.github.io/tssh";
    changelog = "https://github.com/trzsz/trzsz-ssh/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      wineee
      lonnywong
    ];
    mainProgram = "tssh";
  };
})
