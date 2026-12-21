{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libraw,
  onnxruntime,
  sqlite,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rclip";
  version = "5.1.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "yurijmikhalevich";
    repo = "rclip";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-pxdgPLwo217esBhAFtshSqEiGMcBe8+oFx/GYVo1g1M=";
  };

  cargoHash = "sha256-tAgGMpu1y0oTLMsVUJ6SEQoK27+gFd4pOnr33uPiQzs=";

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    libraw
    onnxruntime
    sqlite
  ];

  buildNoDefaultFeatures = true;
  buildFeatures = [ "system-libs" ];

  dontUseCmakeConfigure = true;

  # the integration tests download the model on their first run
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "AI-Powered Command-Line Photo Search Tool";
    homepage = "https://github.com/yurijmikhalevich/rclip";
    changelog = "https://github.com/yurijmikhalevich/rclip/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iynaix ];
    mainProgram = "rclip";
  };
})
