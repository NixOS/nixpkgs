{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  pkg-config,
  fontconfig,
  libxcb,
  libxkbcommon,
  at-spi2-core,
  bash,
  coreutils,
  dbus,
  imagemagick,
  kdePackages,
  libGL,
  openbox,
  util-linux,
  vulkan-loader,
  wayland,
  wl-clipboard,
  xauth,
  xclip,
  xdotool,
  xdpyinfo,
  xorg-server,
  xprop,
  xwayland,
  xwininfo,
}:

let
  x11Tools = [
    bash
    coreutils
    dbus
    imagemagick
    openbox
    util-linux
    xauth
    xclip
    xdotool
    xdpyinfo
    xorg-server
    xprop
    xwininfo
  ];
  kwinTools = [
    kdePackages.kwin
    kdePackages.kservice
    kdePackages.libkscreen
    wl-clipboard
    xwayland
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "agent-workspace-linux";
  version = "0.8.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "agent-sh";
    repo = "agent-workspace-linux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-85aJLrQsUcEwF/wLtzyI5bRYP1VgFd5cPbkm2MbpuSQ=";
  };

  cargoHash = "sha256-25lZM3vPH45WV4qQU+WtzWn7AtLpnU66serlePqzi48=";

  # The relay test starts a session bus without a system-wide D-Bus configuration.
  postPatch = ''
    substituteInPlace src/session/host_services.rs \
      --replace-fail '"--session"' '"--config-file=${dbus}/share/dbus-1/session.conf"'
  '';

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    fontconfig
    libxcb
    libxkbcommon
  ];

  # Avoid fat LTO across the entire GPUI dependency graph.
  env = {
    CARGO_PROFILE_RELEASE_LTO = "off";
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
  };

  nativeCheckInputs = x11Tools;

  postFixup = ''
    # GPUI loads the display and graphics libraries dynamically.
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    } "$out/bin/agent-workspace-linux"
    wrapProgram "$out/bin/agent-workspace-linux" \
      --set-default AGENT_WORKSPACE_ATSPI_REGISTRY ${at-spi2-core}/share/dbus-1/accessibility-services/org.a11y.atspi.Registry.service \
      --suffix PATH : ${lib.makeBinPath (x11Tools ++ kwinTools)}
  '';

  meta = {
    description = "Isolated Linux desktop workspaces for AI agents";
    homepage = "https://github.com/agent-sh/agent-workspace-linux";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.repparw ];
    mainProgram = "agent-workspace-linux";
    platforms = lib.platforms.linux;
  };
})
