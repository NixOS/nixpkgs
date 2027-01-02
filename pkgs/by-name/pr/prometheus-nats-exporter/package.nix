{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "prometheus-nats-exporter";
  version = "0.20.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nats-io";
    repo = "prometheus-nats-exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+5X4qWlVMMbsyHZgVeRaxpyOsyfSYXgdWv2cNu9PMRQ=";
  };

  vendorHash = "sha256-07cltrtsiSzIh9C5exVApbm8QtKqD2RK7w753e34pCE=";

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
    "-X=main.commit=${finalAttrs.src.rev}"
    "-X=main.date=1970-01-01T00:00:00Z"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Exporter for NATS metrics";
    homepage = "https://github.com/nats-io/prometheus-nats-exporter";
    changelog = "https://github.com/nats-io/prometheus-nats-exporter/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ bbigras ];
    mainProgram = "prometheus-nats-exporter";
  };
})
