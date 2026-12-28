{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  obs-studio,
  pkg-config,
  qt6,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "obs-wayland-hotkeys";
  version = "1.1.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "leia-uwu";
    repo = "obs-wayland-hotkeys";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m/AW2glyxJLPWcptZYbZ9Befm4gNmD1V3JDC8hjKtkA=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio plugin to integrate OBS hotkeys with the Wayland global shortcuts portal";
    homepage = "https://github.com/leia-uwu/obs-wayland-hotkeys";
    maintainers = with lib.maintainers; [
      terrorw0lf
      mistyttm
    ];
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})
