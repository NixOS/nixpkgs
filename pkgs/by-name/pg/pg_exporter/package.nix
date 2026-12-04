{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:
buildGo127Module (finalAttrs: {
  pname = "pg_exporter";
  version = "1.6.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "pgsty";
    repo = "pg_exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yd0KYKGzp0A+KKMKK6k8O3wIIhgyyVjGzX9CZE31P+w=";
  };

  vendorHash = "sha256-FM9B5Dq98TmDbt7UbWWK55DphLdw+hcMIb1QFPGN5kg=";

  env.CGO_ENABLED = 0;

  ldflags = [ "-s" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Advanced PostgreSQL & Pgbouncer Metrics Exporter for Prometheus";
    homepage = "https://pigsty.io/docs/pg_exporter";
    changelog = "https://github.com/pgsty/pg_exporter/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "pg_exporter";
    maintainers = [ lib.maintainers.bengsparks ];
  };
})
