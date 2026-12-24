{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  glib,
  cairo,
  pango,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rofi-nerdy";
  version = "0.0.10";

  src = fetchFromGitHub {
    owner = "Rolv-Apneseth";
    repo = "rofi-nerdy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VZmUbE4F1zO9IQLPbwWqdgvVlCkFQQW+rOeAsaBgUzU=";
  };

  cargoHash = "sha256-1hmI/f46Hi0xyXHLw9swUU1MFS1e4dQ2Jfx5RPnPZ/8=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    glib
    cairo
    pango
  ];

  postInstall = ''
    mkdir -p $out/lib/rofi
    mv $out/lib/librofi_nerdy.so $out/lib/rofi/nerdy.so
  '';

  meta = {
    description = "Nerd font icon selector plugin for rofi";
    homepage = "https://github.com/Rolv-Apneseth/rofi-nerdy";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ xavwe ];
    platforms = lib.platforms.linux;
  };
})
