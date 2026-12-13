{
  lib,
  aws-lc,
  fetchFromGitHub,
  rustPlatform,
  stdenv,
  nixosTests,
  pkg-config,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wstunnel";
  version = "11.1.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "erebe";
    repo = "wstunnel";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mgkoulB9+6USkojl7EIPJqeVxwQdH/z54ZMIMq3rxnA=";
  };

  cargoHash = "sha256-K6AQlANNkAm/vZhsQQZrN/QInF9AkAJkVFGoE9he3q4=";

  cargoBuildFlags = [ "--package=wstunnel-cli" ];

  nativeBuildInputs = [
    pkg-config
    versionCheckHook
  ];
  buildInputs = [ aws-lc ];

  __darwinAllowLocalNetworking = true;

  doInstallCheck = true;

  checkFlags = [
    # Tries to launch a test container
    "--skip=tcp::tests::test_proxy_connection"
    "--skip=protocols::tcp::server::tests::test_proxy_connection"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # QUIC sessions cannot be opened in the Darwin sandbox
    "--skip=test_integrations::test_tcp_tunnel_webtransport"
    "--skip=test_integrations::test_udp_tunnel_webtransport"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      nixosTest = nixosTests.wstunnel;
    };
  };

  meta = {
    description = "Tunnel all your traffic over Websocket or HTTP2 - Bypass firewalls/DPI";
    homepage = "https://github.com/erebe/wstunnel";
    changelog = "https://github.com/erebe/wstunnel/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      raylas
      rvdp
      neverbehave
    ];
    mainProgram = "wstunnel";
  };
})
