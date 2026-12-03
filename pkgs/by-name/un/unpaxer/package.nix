{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  libarchive,
  libjpeg_turbo,
  xz,
  zstd,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "unpaxer";
  version = "0.3.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Kris-Taileer";
    repo = "UNpaXer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-awebF0GL3CpJBbMI9Ej5kj+VX+PWeeBpaHhn+hZmEMM=";
  };

  cargoHash = "sha256-yxk85vHhRI/g+X/cLFQNlK//P5uzKRXoHT8Yj8eMltU=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libarchive
    libjpeg_turbo
    xz
    zstd
  ];

  buildFeatures = [ "zstd/pkg-config" ];

  postInstall = ''
    install -Dm644 -t "$out/share/doc/unpaxer" LICENSE NOTICE
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Recursive extractor for archives and embedded files";
    homepage = "https://github.com/Kris-Taileer/UNpaXer";
    changelog = "${finalAttrs.meta.homepage}/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.Kris-Taileer ];
    mainProgram = "unpaxer";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
  };
})
