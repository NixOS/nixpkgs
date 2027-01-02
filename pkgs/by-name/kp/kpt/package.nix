{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "kpt";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "kptdev";
    repo = "kpt";
    rev = "v${finalAttrs.version}";
    hash = "sha256-YxiXRm8e73ueZ50QpIrIUQqB/ulAi4LwOQQCeqbIUuE=";
  };

  vendorHash = "sha256-kyv3IV8qTbh8FwHAZ1yKV8G3mIWaePMOzesW6zsFmt4=";

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/kptdev/kpt/run.version=${finalAttrs.version}"
  ];

  meta = {
    description = "Automate Kubernetes Configuration Editing";
    mainProgram = "kpt";
    homepage = "https://github.com/kptdev/kpt";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
})
