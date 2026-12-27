{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,

  pkg-config,
  libudev-zero,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rogcat";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "flxo";
    repo = "rogcat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-N5MbHPOGR/BJYUfPufk4y0MEb6asMD/MdlXU436rrxA=";
  };

  cargoHash = "sha256-MO3YtcabrvHGrRUlR6Hr/yrcuxfhzimjm6hr3mPghUQ=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libudev-zero
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  meta = {
    description = "Adb logcat wrapper";
    homepage = "https://github.com/flxo/rogcat";
    changelog = "https://github.com/flxo/rogcat/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ genga898 ];
    mainProgram = "rogcat";
    platforms = lib.platforms.linux;
  };
})
