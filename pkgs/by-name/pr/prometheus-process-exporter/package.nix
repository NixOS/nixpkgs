{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "process-exporter";
  version = "0.8.7";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ncabatoff";
    repo = "process-exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dxXBhrZdYM+mH73K/cdaSmfzbzZaPJYCTzcfXGYMlyY=";
  };

  vendorHash = "sha256-3uhwP8WgZ+zmP6Ex1xcQIj/qGoAot/YC3Vu+leMqEQ4=";

  postPatch = ''
    substituteInPlace proc/read_test.go --replace-fail /bin/cat cat
    # Otherwise this tests fails on a kernel with CONFIG_ARM64_16K_PAGES
    substituteInPlace proc/read_test.go --replace-fail \
      'ResidentBytes: 0x7b1000,' \
      'ResidentBytes: 0x7b1000 * uint64(os.Getpagesize()) / 4096,'
  '';

  ldflags = [
    "-s"
    "-X github.com/prometheus/common/version.Branch=master"
    "-X github.com/prometheus/common/version.BuildDate=1970-01-01T00:00:00Z"
    "-X github.com/prometheus/common/version.BuildUser=goreleaser"
    "-X github.com/prometheus/common/version.Revision=${finalAttrs.src.rev}"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.tests = { inherit (nixosTests.prometheus-exporters) process; };

  meta = {
    description = "Prometheus exporter that mines /proc to report on selected processes";
    homepage = "https://github.com/ncabatoff/process-exporter";
    changelog = "https://github.com/ncabatoff/process-exporter/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ _1000101 ];
    mainProgram = "process-exporter";
    platforms = lib.platforms.linux;
  };
})
