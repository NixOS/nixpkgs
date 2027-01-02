{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  ffmpeg_8,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gifski";
  version = "1.34.0-unstable-2026-06-17";

  src = fetchFromGitHub {
    owner = "ImageOptim";
    repo = "gifski";
    rev = "61ac230f65374c70f238cb35f9247cd22b4672f1";
    hash = "sha256-6BvLU9Hbrfhep/SAstPqP4yOXDZa2yxBLYn4aWbqcWE=";
  };

  cargoHash = "sha256-vaNVZXkgYHLzz/p3nMH0zQZYuF9y3+3vgwjyxHathq0=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    ffmpeg_8
  ];

  buildFeatures = [ "video" ];

  meta = {
    description = "GIF encoder based on libimagequant (pngquant)";
    homepage = "https://gif.ski/";
    changelog = "https://github.com/ImageOptim/gifski/commit/${finalAttrs.src.rev}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ udf ];
    mainProgram = "gifski";
  };
})
