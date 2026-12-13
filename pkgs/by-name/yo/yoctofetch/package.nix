{
  lib,
  stdenv,
  fetchFromCodeberg,
  asciidoctor,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yoctofetch";
  version = "2.1.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromCodeberg {
    owner = "Phosphenius";
    repo = "yoctofetch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T6seBT9F629xEMWJ5mxZGDN47xk6lKNfFfera5vPbFs=";
  };

  nativeBuildInputs = [ asciidoctor ];

  meta = {
    description = "Fast and low footprint system fetch tool for the Linux UAPI";
    longDescription = "This package provides a system fetch tool, similar to `neofetch`, `fastfetch`, etc. It is lightweight and has a focus on performance. It can be used as a greeter by starting it from `~/.bashrc` for example.";
    license = lib.licenses.agpl3Plus;
    homepage = "https://phosphenius.codeberg.page/yoctofetch/";
    changelog = "https://codeberg.org/Phosphenius/yoctofetch/releases/tag/v${finalAttrs.src.tag}";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    maintainers = with lib.maintainers; [ Phosphenius ];
    mainProgram = "yoctofetch";
  };
})
