{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "extest";
  version = "1.0.5";

  src = fetchFromGitHub {
    owner = "Supreeeme";
    repo = "extest";
    rev = finalAttrs.version;
    hash = "sha256-mFy2fTeQtzzFefeXG88kufwWmGbjoEJ9ZQ/SLoJyjTU=";
  };

  cargoHash = "sha256-u+aOOMej9ZtkKgVAHWfQyQTAiK116DjAeumdzG2Hqzo=";

  meta = {
    description = "X11 XTEST reimplementation primarily for Steam Controller on Wayland";
    homepage = "https://github.com/Supreeeme/extest";
    platforms = lib.platforms.linux;
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.puffnfresh ];
  };
})
