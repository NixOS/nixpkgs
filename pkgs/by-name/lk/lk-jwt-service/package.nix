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
  version = "0.10.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "lk-jwt-service";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ne5NyRX5Vl66mxem9gaaAEYL+zZdbr6MGvB/8solfJk=";
  };

  cargoHash = "sha256-PzixNYycRNz1+3ET7KCyIlYXmVJaJDx/ihWqLAapa0A=";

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
