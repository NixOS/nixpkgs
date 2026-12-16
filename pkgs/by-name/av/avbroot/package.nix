{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  protobuf,
  bzip2,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "avbroot";
  version = "3.41.0";

  src = fetchFromGitHub {
    owner = "chenxiaolong";
    repo = "avbroot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RPNOztqMxs2g9D82+Xa3CoiMSnSCBpbU/HKDCGUXjXQ=";
  };

  cargoHash = "sha256-+hH5gfYq/Sr6D2Gze2eo5m3I22xdLhXHH3N48wZam6I=";

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [ bzip2 ];

  meta = {
    description = "Sign (and root) Android A/B OTAs with custom keys while preserving Android Verified Boot";
    homepage = "https://github.com/chenxiaolong/avbroot";
    changelog = "https://github.com/chenxiaolong/avbroot/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ oluceps ];
    mainProgram = "avbroot";
  };
})
