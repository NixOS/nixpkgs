{
  lib,
  python3Packages,
  fetchFromGitHub,
  ffmpeg-full,
  versionCheckHook,
  nix-update-script,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ffmpeg-quality-metrics";
  version = "3.15.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "slhck";
    repo = "ffmpeg-quality-metrics";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sDhwJYHxnOloKbD8yi71PGK8PaUHRkJhkOdFz8TfMo8=";
  };

  build-system = with python3Packages; [ uv-build ];

  dependencies = with python3Packages; [
    ffmpeg-progress-yield
    tqdm
  ];

  # VMAF needs an ffmpeg built with libvmaf
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ffmpeg-full ])
  ];

  nativeCheckInputs = [
    ffmpeg-full
    python3Packages.pytestCheckHook
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  pythonImportsCheck = [ "ffmpeg_quality_metrics" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Calculate video quality metrics with FFmpeg (SSIM, PSNR, VMAF, VIF)";
    homepage = "https://github.com/slhck/ffmpeg-quality-metrics";
    changelog = "https://github.com/slhck/ffmpeg-quality-metrics/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      # bundled VMAF models
      bsd2Patent
    ];
    mainProgram = "ffmpeg-quality-metrics";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ antonkesy ];
  };
})
