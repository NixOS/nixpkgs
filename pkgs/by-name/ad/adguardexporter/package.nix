{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "adguardexporter";
  version = "1.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "znandev";
    repo = "adguardexporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0sta8lbN4BSPZbO2vxh2prx5JZZsckOThbojMLLJfkw=";
  };

  vendorHash = "sha256-daVQBj4MfFKwxEuX/PVdqDRKNXSQ0+/QQ5/1D/P6Rdo=";

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Prometheus exporter for AdGuard Home";
    homepage = "https://github.com/znandev/adguardexporter";
    changelog = "https://github.com/znandev/adguardexporter/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tioan ];
    mainProgram = "adguardexporter";
    platforms = lib.platforms.unix;
  };
})
