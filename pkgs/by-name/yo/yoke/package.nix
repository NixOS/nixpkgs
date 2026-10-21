{
  lib,
  fetchFromGitHub,
  buildGo127Module,
  replaceVars,
}:

buildGo127Module (finalAttrs: {
  pname = "yoke";
  version = "0.24.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "yokecd";
    repo = "yoke";
    tag = "v${finalAttrs.version}";
    hash = "sha256-13ZmzeFNIlkDhrYZh6zj//Vko+zBUIu0fFraoKHbr+Q=";
  };

  subPackages = [
    "cmd/yoke"
    "cmd/atc-installer"
    "cmd/atc"
    "cmd/helm2go"
    "cmd/yokecd"
    "cmd/yokecd-installer"
  ];
  vendorHash = "sha256-E2i5MYk8s0yGbMTvSxQKGTjsfDaUXZik6KL8BDRdU6Q=";

  # Yoke's test suite involves spinning up a mini kubernetes cluster using `kind`
  # so we disable it.
  doCheck = false;
  patches = [
    # patch out debug.ReadBuildInfo since version information is not available with buildGoModule
    (replaceVars ./version.patch {
      version = "v${finalAttrs.version}";
    })
  ];

  meta = {
    homepage = "https://yokecd.github.io/";
    license = lib.licenses.mit;
    description = "Infrastructure-as-code package deployer for Kubernetes";
    maintainers = with lib.maintainers; [ rschulman ];
  };
})
