{
  lib,
  stdenv,
  buildPythonPackage,
  fetchPypi,
  python,

  # nativeBuildInputs
  autoAddDriverRunpath,
  autoPatchelfHook,

  # shared version
  nvidia-cutlass-dsl-libs-base,
}:

let
  inherit (nvidia-cutlass-dsl-libs-base) version;
  inherit (stdenv.hostPlatform) system;

  platform =
    {
      x86_64-linux = "manylinux_2_28_x86_64";
      aarch64-linux = "manylinux_2_28_aarch64";
    }
    .${system} or (throw "nvidia-cutlass-dsl-tools is not supported on ${system}");

  pyShortVersion = "cp${builtins.replaceStrings [ "." ] [ "" ] python.pythonVersion}";
  pyAbiVersion = pyShortVersion + lib.optionalString python.isFreeThreaded "t";

  hashes = {
    x86_64-linux = {
      cp311 = "sha256-zymExLOZht7iK0WYcRi/D/rRtWCLYvLAU/YbxadMbwQ=";
      cp312 = "sha256-vEHPlADvESUHwQjbSrwHFgmtIYq8rkw0Ituc+h3LqyQ=";
      cp313 = "sha256-Uf7cxMB7Dyc1zrreVL2aupt1MjTHv47ujWIJ+kLwtTc=";
      cp314 = "sha256-KM2g865kgtahViSqlBS81rU4Mq/5tmfFT8zCoBK0AJM=";
      cp314t = "sha256-gFBzwKdmeEQsFjXPqT/nitE89fSu0sisdRF/H5Q6lm8=";
    };
    aarch64-linux = {
      cp311 = "sha256-uvGk4FT6H7/azCFUMN+ZAtCDs+o/aujaARjgZnoMc7w=";
      cp312 = "sha256-yDC2ZIVQ1jTKn4FJGPH+50BGQyPiGgif/ABDLyWHjxA=";
      cp313 = "sha256-sdD426EhKSI9nRBEmrYgAtKrBiXXIT3IIbaBST3BJ84=";
      cp314 = "sha256-DSX1bLTwn/RIUClgHic1gwNrvHmritD/jG9GYcgmKoQ=";
      cp314t = "sha256-vA/T4HvniJPtXI0rMatYRl76iDuGGp5iXwR18oXQCD8=";
    };
  };
in
buildPythonPackage (finalAttrs: {
  pname = "nvidia-cutlass-dsl-tools";
  inherit version;
  format = "wheel";

  src = fetchPypi {
    pname = "nvidia_cutlass_dsl_tools";
    inherit version platform;
    format = "wheel";
    dist = pyShortVersion;
    python = pyShortVersion;
    abi = pyAbiVersion;
    hash =
      hashes.${system}.${pyAbiVersion}
        or (throw "No tools wheel hash specified for '${system}.${pyAbiVersion}'");
  };

  nativeBuildInputs = [
    autoAddDriverRunpath
    autoPatchelfHook
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libcuda.so.1"
  ];

  # The wheel uses a .pth file to expose `tool_packages/iket`. Python does not process .pth files
  # in directories supplied through PYTHONPATH, so also expose `iket` with a direct symlink.
  postInstall = ''
    ln -s nvidia_cutlass_dsl_tools/tool_packages/iket "$out/${python.sitePackages}/iket"
  '';

  pythonImportsCheck = [ "iket" ];

  doInstallCheck = true;
  installCheckPhase = ''
    export PYTHONPATH="$out/${python.sitePackages}''${PYTHONPATH:+:$PYTHONPATH}"
    $out/bin/run-iket --help >/dev/null
  '';

  meta = {
    description = "In-Kernel Event Tracing tools for the NVIDIA CUTLASS Python DSL";
    homepage = "https://github.com/NVIDIA/cutlass";
    changelog = "https://github.com/NVIDIA/cutlass/blob/v${finalAttrs.version}/CHANGELOG.md";
    mainProgram = "run-iket";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.nvidiaCutlassDsl;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
