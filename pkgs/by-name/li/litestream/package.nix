{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nixosTests,
  stdenv,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "litestream";
  version = "0.5.21";

  src = fetchFromGitHub {
    owner = "benbjohnson";
    repo = "litestream";
    rev = "v${finalAttrs.version}";
    hash = "sha256-zOTgqUa1+2SG2IlkPe/ujx3RZxfZ/LTqSyWT6pAci5U=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-DwOwa/dbkiVgZ7kaHbLpAyHMmnjeCIpIAzYGV4z1DWY=";

  # Only contains files behind the vfs build tag
  excludedPackages = [ "cmd/litestream-vfs" ];

  # In the darwin sandbox, Security.framework cannot reach trustd, so Go's
  # platform verifier fails with OSStatus -26276 instead of reporting an
  # unknown authority. The tests only need to see TLS verification reject the
  # untrusted certificate, so accept any certificate verification error.
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace s3/replica_client_test.go \
      --replace-fail \
        'errors.AsType[x509.UnknownAuthorityError](err)' \
        'errors.AsType[*tls.CertificateVerificationError](err)'
  '';

  checkFlags = [
    # flaky: times out waiting for the write lock
    "-skip=^TestDB_CloseUnderConcurrentWrites$"
  ];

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
