{
  lib,
  gcc16Stdenv,
  fetchFromGitHub,
  cmake,
  hyprgraphics,
  hyprlang,
  hyprwayland-scanner,
  libdrm,
  libgbm,
  libxkbcommon,
  nix-update-script,
  pam,
  pkg-config,
  sdbus-cpp_2,
  versionCheckHook,
  wayland,
  wayland-protocols,
  wayland-scanner,
}:

gcc16Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprlock";
  version = "0.9.8";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprlock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WThhHVl6eX0SmxjV92xJUT1MiBNipxImnSfWAyiVKy4=";
  };

  nativeBuildInputs = [
    cmake
    hyprwayland-scanner
    pkg-config
  ];

  buildInputs = [
    hyprgraphics
    hyprlang
    libdrm
    libgbm
    libxkbcommon
    pam
    sdbus-cpp_2
    wayland
    wayland-protocols
    wayland-scanner # provides wayland.xml via pkg-config
  ];

  cmakeBuildType = "RelWithDebInfo";
  separateDebugInfo = true;

  # Hyprlock looks for its config in XDG_CONFIG_DIRS.
  postInstall = ''
    mkdir -p $out/etc/xdg/hypr
    ln -s $out/share/hypr/hyprlock.conf $out/etc/xdg/hypr/
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Hyprland's GPU-accelerated screen locking utility";
    homepage = "https://github.com/hyprwm/hyprlock";
    changelog = "https://github.com/hyprwm/hyprlock/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ iynaix ];
    teams = [ lib.teams.hyprland ];
    mainProgram = "hyprlock";
    platforms = lib.platforms.linux;
  };
})
