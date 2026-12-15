{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  sonobuoy,
}:

# SHA of ${finalAttrs.version} for the tool's help output. Unfortunately this is needed in build flags.
# The update script can update this automatically, the comment is used to find the line.
let
  rev = "1d3826dfb583f54373aafa9ad0fbb2bc1839960e"; # update-commit-sha
in
buildGoModule (finalAttrs: {
  pname = "sonobuoy";
  version = "0.57.6"; # Do not forget to update `rev` above

  ldflags =
    let
      t = "github.com/vmware-tanzu/sonobuoy";
    in
    [
      "-s"
      "-X ${t}/pkg/buildinfo.Version=v${finalAttrs.version}"
      "-X ${t}/pkg/buildinfo.GitSHA=${rev}"
      "-X ${t}/pkg/buildDate=unknown"
    ];

  src = fetchFromGitHub {
    owner = "vmware-tanzu";
    repo = "sonobuoy";
    rev = "v${finalAttrs.version}";
    hash = "sha256-tptwC/yt2FSVTn/UbTFgF3eimHksn0cIbXL3QUUoW7I=";
  };

  vendorHash = "sha256-CbQ7fZAGFN+2mL1lSJNmy0rv5OcZryzo0StOKXu3mgY=";

  subPackages = [ "." ];

  passthru = {
    updateScript = ./update.sh;
    tests.version = testers.testVersion {
      package = sonobuoy;
      command = "sonobuoy version";
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Diagnostic tool that makes it easier to understand the state of a Kubernetes cluster";
    longDescription = ''
      Sonobuoy is a diagnostic tool that makes it easier to understand the state of
      a Kubernetes cluster by running a set of Kubernetes conformance tests in an
      accessible and non-destructive manner.
    '';

    homepage = "https://sonobuoy.io";
    changelog = "https://github.com/vmware-tanzu/sonobuoy/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "sonobuoy";
    maintainers = with lib.maintainers; [
      carlosdagos
      saschagrunert
      wilsonehusin
    ];
  };
})
