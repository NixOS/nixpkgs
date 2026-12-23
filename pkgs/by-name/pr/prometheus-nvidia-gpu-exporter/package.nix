{
  lib,
  stdenv,
  autoAddDriverRunpath,
  buildGo127Module,
  fetchFromGitHub,
}:

buildGo127Module (finalAttrs: {
  pname = "prometheus-nvidia-gpu-exporter";
  version = "2.0.0";

  env.CGO_ENABLED = if stdenv.hostPlatform.isLinux then "1" else "0";

  src = fetchFromGitHub {
    owner = "utkuozdemir";
    repo = "nvidia_gpu_exporter";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Qpzrrf7a6GH3AyrVHyl+Cizs1r6Nfxtptd8bqRlAE2c=";
  };

  vendorHash = "sha256-THFTSJPkBy8rAG2fF/ZAdzhiJ7CWtm7Z8ptNvL/Lq38=";

  nativeBuildInputs = lib.optional stdenv.hostPlatform.isLinux autoAddDriverRunpath;

  # go-nvml loads the driver at runtime and guards optional symbols before use.
  hardeningDisable = lib.optional stdenv.hostPlatform.isLinux "bindnow";

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/prometheus/common/version.Version=${finalAttrs.version}"
    "-X=github.com/prometheus/common/version.Revision=${finalAttrs.src.rev}"
    "-X=github.com/prometheus/common/version.Branch=${finalAttrs.src.rev}"
    "-X=github.com/prometheus/common/version.BuildUser=nixbld@nixpkgs"
    "-X=github.com/prometheus/common/version.BuildDate=1970-01-01T00:00:00Z"
  ];

  meta = {
    description = "Nvidia GPU exporter for prometheus using nvidia-smi binary or NVML";
    homepage = "https://github.com/utkuozdemir/nvidia_gpu_exporter";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ck3d ];
    mainProgram = "nvidia_gpu_exporter";
  };
})
