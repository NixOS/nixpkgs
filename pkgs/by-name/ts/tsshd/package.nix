{
  lib,
  buildGoModule,
  fetchFromGitHub,
  fetchpatch,
  python3,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "tsshd";
  version = "0.1.11";

  src = fetchFromGitHub {
    owner = "trzsz";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-WJ951pYymDkNDdEZiHM9XNG8+IJgeMVhZPlUwH2un2Q=";
  };

  vendorHash = "sha256-45UmfPskyoamoFV+gXnHvqakH0g3C5nRFS80HfXiR2Q=";

  ldflags = [
    "-s"
    "-w"
  ];

  patches = [
    (fetchpatch {
      name = "session-tests-0.1.11.patch";
      url = "https://github.com/trzsz/tsshd/commit/f1c022780e481b809e46febf5249c9705133603b.patch";
      hash = "sha256-xBFhaMt5bfyNBIzPAmORigvjuiiXylhkh3Fes1r06Z0=";
    })
  ];

  # Enable for upstream KCP and QUIC tests which require UDP binding on localhost
  __darwinAllowLocalNetworking = true;

  doInstallCheck = true;
  nativeCheckInputs = [
    versionCheckHook
    python3
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "UDP-based SSH server for the trzsz-ssh (tssh) client with seamless roaming and auto-reconnect";
    homepage = "https://trzsz.github.io/tsshd";
    changelog = "https://github.com/trzsz/tsshd/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      ljxfstorm
      lonnywong
    ];
    mainProgram = "tsshd";
  };
})
