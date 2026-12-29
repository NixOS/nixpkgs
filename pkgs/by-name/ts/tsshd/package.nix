{
  lib,
  buildGoModule,
  fetchFromGitHub,
  python3,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "tsshd";
  version = "0.1.12";

  src = fetchFromGitHub {
    owner = "trzsz";
    repo = finalAttrs.pname;
    tag = "v${finalAttrs.version}";
    hash = "sha256-xDtjxtwnDbeMOiNgbB93UfAdhRsf4GGMaIMOTdpbs0w=";
  };

  vendorHash = "sha256-SLc0tBo1OJ7NPbUO/8ZT07i+eEPg+yW8CjNidxGnOJs=";

  ldflags = [
    "-s"
    "-w"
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
