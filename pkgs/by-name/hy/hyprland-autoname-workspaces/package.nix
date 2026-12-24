{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hyprland-autoname-workspaces";
  version = "1.2.1";

  src = fetchFromGitHub {
    owner = "hyprland-community";
    repo = "hyprland-autoname-workspaces";
    rev = finalAttrs.version;
    hash = "sha256-hmuM9OlIysIjtZuA/uhTnxxfv4/4iSlokvYZYdhnx6Y=";
  };

  cargoHash = "sha256-+WsE5j2tsktgn9kanEQuFA0KXXvZPCURfgAsmBID268=";

  doCheck = false;

  meta = {
    description = "Automatically rename workspaces with icons of started applications";
    homepage = "https://github.com/hyprland-community/hyprland-autoname-workspaces";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ donovanglover ];
    mainProgram = "hyprland-autoname-workspaces";
    platforms = lib.platforms.linux;
  };
})
