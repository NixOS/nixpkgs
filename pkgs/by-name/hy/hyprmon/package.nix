{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:
buildGoModule (finalAttrs: {
  pname = "hyprmon";
  version = "0.0.18";

  src = fetchFromGitHub {
    owner = "erans";
    repo = "hyprmon";
    rev = "v${finalAttrs.version}";
    hash = "sha256-9s0NVJBXLgIKbJU2CLAslnt45VYL8wP/nAjGhs91pCM=";
  };

  vendorHash = "sha256-CwFkibfu52LUaGRCloyHFADSOxiISDTjpaYegkdwsm0=";

  meta = {
    description = "TUI monitor configuration tool for Hyprland with visual layout, drag-and-drop, and profile management";
    inherit (finalAttrs.src.meta) homepage;
    changelog = "${finalAttrs.src.meta.homepage}/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ onatustun ];
    mainProgram = "hyprmon";
    platforms = lib.platforms.linux;
  };
})
