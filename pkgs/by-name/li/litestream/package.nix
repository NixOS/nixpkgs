{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nixosTests,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "litestream";
  version = "0.5.19";

  src = fetchFromGitHub {
    owner = "benbjohnson";
    repo = "litestream";
    rev = "v${finalAttrs.version}";
    hash = "sha256-EGVeRauq6LmV35LxIvmNP6aAtaWjAOWq4ny9kKxvhUY=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-tK5+dTwWV+aKhkV2rKorLpeDufTDLTRBJ7CG0cDU6e8=";

  # httptest servers in tests
  __darwinAllowLocalNetworking = true;

  passthru.tests = {
    inherit (nixosTests) litestream;
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "litestream version";
    };
  };

  meta = {
    description = "Streaming replication for SQLite";
    mainProgram = "litestream";
    license = lib.licenses.asl20;
    homepage = "https://litestream.io/";
    maintainers = with lib.maintainers; [
      fbrs
      konradmalik
    ];
  };
})
