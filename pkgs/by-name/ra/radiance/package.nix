{
  lib,
  cmake,
  ctestCheckHook,
  fetchFromCodeberg,
  ninja,
  pkg-config,
  stdenv,
  nix-update-script,

  rocmPackages,
  rocmGpuTargets ? rocmPackages.clr.localGpuTargets or rocmPackages.clr.gpuTargets,

  ffmpeg,
  openssl,
}:
let
  # Supported targets extracted from upstream README
  # https://codeberg.org/StillDeadcode/radiance
  radianceGpuTargets = lib.forEach [
    "906"
    "908"
    "1030"
    "1036"
    "1100"
    "1101"
    "1102"
    "1103"
    "1150"
    "1151"
    "1200"
    "1201"
  ] (target: "gfx${target}");
  supportedRocmGpuTargets = lib.intersectLists radianceGpuTargets rocmGpuTargets;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "radiance";
  version = "2.13.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromCodeberg {
    owner = "StillDeadcode";
    repo = "radiance";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+DkdqbSM3W1IE6OpLheOSNMEgH/OHmC/tN8PuxfT7ZQ=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    ffmpeg
    openssl
    rocmPackages.clr
  ];

  # inkling2.cpp fails without this
  hardeningDisable = [ "format" ];

  env = {
    ROCM_PATH = "${rocmPackages.clr}/bin";
  };

  cmakeFlags = [
    (lib.cmakeFeature "RAD_GPU_TARGETS" (builtins.concatStringsSep ";" supportedRocmGpuTargets))
    (lib.cmakeFeature "CMAKE_HIP_COMPILER" "${rocmPackages.clr.hipClangPath}/clang++")
  ];

  doCheck = true;
  dontUseNinjaCheck = true;

  nativeCheckInputs = [
    ctestCheckHook
  ];

  # Extracted from the upstream build script
  # https://codeberg.org/StillDeadcode/radiance/src/tag/v2.13.0/build.sh#L56
  ctestFlags = [
    "-L"
    "^fast$"
    "--no-tests=error"
  ];

  disabledTests = [
    # Hardware dependent tests?
    "sched_test"
    "gbnf_test_shard2"
    "runtime_test"
    "avx_check"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Radiance is a modular inference engine for AMD accelerators and x86 cpus";
    homepage = "https://codeberg.org/StillDeadcode/radiance";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ wulfsta ];
    mainProgram = "radiance";
    platforms = lib.platforms.linux;
    broken = supportedRocmGpuTargets == [ ];
  };
})
