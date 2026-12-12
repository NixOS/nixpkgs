{
  lib,
  meson,
  fetchFromGitHub,
  ninja,
  mkHyprlandPlugin,
  nix-update-script,
}:
mkHyprlandPlugin (finalAttrs: {
  pluginName = "hyprtasking";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "raybbian";
    repo = "hyprtasking";
    rev = "ad97f082d661f521f783749c50caad9e2509f9d8";
    hash = "sha256-Wmby6ZVAKaYbJU1m1ADIjKKcPcGl8fYTtaWuNHtaGRw=";
  };

  nativeBuildInputs = [
    meson
    ninja
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    homepage = "https://github.com/raybbian/hyprtasking";
    description = "Powerful workspace management plugin for Hyprland";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ rachalaraj ];
  };
})
