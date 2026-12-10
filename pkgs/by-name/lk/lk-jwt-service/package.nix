{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nixosTests,
  pkg-config,
  aws-lc,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lk-jwt-service";
  version = "0.11.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "lk-jwt-service";
    tag = "v${finalAttrs.version}";
    hash = "sha256-04GjiGizpO/cbENwsl6y/JYgliSSWFYQVWNehJoLlHA=";
  };

  cargoHash = "sha256-huSgbN7CsCZwWw8IuBZXkFR9Tc5Uesguunlrzfn5f1M=";

  buildInputs = [
    aws-lc
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  # Tests spawn a local webserver
  __darwinAllowLocalNetworking = true;

  checkInputs = [
    cacert
  ];

  checkFlags = [
    # these error out if they can't find /etc/resolv.conf
    "--skip=helper::tests::test_exchange_openid_userinfo_success"
    "--skip=helper::tests::test_federation_client_resolves_explicit_port"
    "--skip=helper::tests::test_federation_client_resolves_ip_literals"
  ];

  passthru.tests = nixosTests.lk-jwt-service;

  meta = {
    changelog = "https://github.com/element-hq/lk-jwt-service/releases/tag/${finalAttrs.src.tag}";
    description = "Minimal service to issue LiveKit JWTs for MatrixRTC";
    homepage = "https://github.com/element-hq/lk-jwt-service";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      kilimnik
      rntpts
    ];
    mainProgram = "lk-jwt-service";
  };
})
