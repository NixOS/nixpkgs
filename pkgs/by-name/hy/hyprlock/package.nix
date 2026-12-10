{
  lib,
  gcc16Stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  pkg-config,
  libxkbcommon,
  hyprgraphics,
  hyprlang,
  hyprwayland-scanner,
  pam,
  sdbus-cpp_2,
  systemdLibs,
  wayland,
  wayland-protocols,
  wayland-scanner,
  libdrm,
  libgbm,
  nix-update-script,
}:

gcc16Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprlock";
  version = "0.9.7";

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprlock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P8pBEk0fKsYlWfYe/Qrt1ovGa5fPSFlqRPn2D3nMV6w=";
  };

  patches = [
    # Fix compatibility with hyprgraphics 0.8.0.
    (fetchpatch {
      name = "hyprgraphics-0.8.0-compatibility.patch";
      url = "https://github.com/hyprwm/hyprlock/commit/5a8cc099d6aa.patch";
      hash = "sha256-b8fm8sy6BbsDVKN4Wj+0koVS3et2J4e/UqMw8XKoPR8=";
      includes = [
        "src/defines.hpp"
        "src/renderer/AsyncResourceManager.hpp"
      ];
    })
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    hyprwayland-scanner
    wayland-scanner
  ];

  buildInputs = [
    hyprgraphics
    hyprlang
    libdrm
    libxkbcommon
    libgbm
    pam
    sdbus-cpp_2
    systemdLibs
    wayland
    wayland-protocols
  ];

  # Install hyprlock config in location upstream looks
  # https://github.com/hyprwm/hyprlock/blob/c976b6a1d135d3743556dc225c80e24918ef1fd5/src/config/ConfigManager.cpp#L185-L191
  # https://github.com/hyprwm/hyprutils/blob/6a8bc9d2a4451df12f5179dc0b1d2d46518a90ab/src/path/Path.cpp#L71-L72
  postInstall = ''
    mkdir -p $out/etc/xdg/hypr
    ln -s $out/share/hypr/hyprlock.conf $out/etc/xdg/hypr/hyprlock.conf
  '';

  cmakeBuildType = "RelWithDebInfo";
  separateDebugInfo = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Hyprland's GPU-accelerated screen locking utility";
    homepage = "https://github.com/hyprwm/hyprlock";
    changelog = "https://github.com/hyprwm/hyprlock/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      iynaix
    ];
    teams = [ lib.teams.hyprland ];
    mainProgram = "hyprlock";
    platforms = lib.platforms.linux;
  };
})
