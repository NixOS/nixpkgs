{
  alsa-lib,
  autoPatchelfHook,
  cage,
  cmake,
  dav1d,
  dbus,
  fetchFromGitHub,
  lib,
  libinput,
  libx11,
  libxcursor,
  libxext,
  libxrandr,
  libxcb,
  libxi,
  libxkbcommon,
  nix-update-script,
  openssl,
  openvr,
  openxr-loader,
  pipewire,
  pkg-config,
  procps,
  pulseaudio,
  replaceVars,
  rustPlatform,
  shaderc,
  stdenv,
  testers,
  vulkan-headers,
  vulkan-loader,
  wayland,
  wayvr,
  xwayland-satellite,
  withOpenVR ? !stdenv.hostPlatform.isAarch64,
  withWhisper ? true,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wayvr";
  version = "26.12.0";

  src = fetchFromGitHub {
    owner = "wayvr-org";
    repo = "wayvr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-geI4LtDDZ8b7qUNcfoiFSegKz5jgjMWR6k7DBgD6UqA=";
  };

  patches = [
    (replaceVars ./use-system-xwayland-satellite.patch {
      xwayland-satellite = lib.getExe xwayland-satellite;
    })
  ];

  cargoHash = "sha256-Wjfx3mwxqVgg0Vv+w6hVFXoW9cgll2wSjy+vjM78Eas=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    autoPatchelfHook
  ]
  ++ lib.optionals withWhisper [
    # Unfortunately whisper-rs-sys does not seem to have an option to
    # link against system whisper.cpp
    cmake
    shaderc
  ];

  buildInputs = [
    alsa-lib
    dav1d
    dbus
    libinput
    # X dependencies are dlopen'd at runtime by uidev
    libx11
    libxext
    libxrandr
    libxcb
    libxkbcommon
    openssl
    openxr-loader
    pipewire

    # only dlopen'd at runtime by uidev
    libxcursor
    libxi
    wayland
    vulkan-loader
  ]
  ++ lib.optionals withOpenVR [ openvr ]
  ++ lib.optionals withWhisper [ vulkan-headers ];

  env.SHADERC_LIB_DIR = "${lib.getLib shaderc}/lib";

  postPatch = ''
    substituteInPlace wlx-common/src/pactl_wrapper.rs \
      --replace-fail '"pactl"' '"${lib.getExe' pulseaudio "pactl"}"'

    substituteInPlace dash-frontend/src/views/app_launcher.rs \
      --replace-fail '"cage"' '"${lib.getExe cage}"'
    # steam_utils also calls xdg-open as well as steam. Those should probably be pulled from the environment
    substituteInPlace dash-frontend/src/util/steam_utils.rs \
      --replace-fail '"pkill"' '"${lib.getExe' procps "pkill"}"'
  '';

  buildNoDefaultFeatures = true;
  buildFeatures = [
    "openxr"
    "osc"
    "x11"
    "wayland"
  ]
  ++ lib.optionals withOpenVR [ "openvr" ]
  ++ lib.optionals withWhisper [ "whisper" ];

  checkFlags = [ "--skip=test::tests::lang_json_files_contain_all_keys" ];

  postInstall = ''
    install -D wayvr/wayvr.desktop -t $out/share/applications
    install -D wayvr/wayvr.svg -t $out/share/icons/hicolor/scalable/apps

    rm $out/bin/prost_build
  '';

  preFixup = ''
    patchelf \
      --add-needed libwayland-client.so.0 \
      --add-needed libwayland-cursor.so.0 \
      --add-needed libwayland-egl.so.1 \
      --add-needed libX11.so.6 \
      --add-needed libxcb.so.1 \
      --add-needed libXcursor.so.1 \
      --add-needed libXi.so.6 \
      --add-needed libvulkan.so.1 \
      --add-needed libxkbcommon.so.0 \
      $out/bin/uidev
  '';

  passthru = {
    tests.testVersion = testers.testVersion { package = wayvr; };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Your way to enjoy VR on Linux! Access your Wayland/X11 desktop from SteamVR/Monado (OpenVR+OpenXR support)";
    homepage = "https://github.com/wayvr-org/wayvr";
    license = with lib.licenses; [
      gpl3Only
      mit # wayvr-ipc
    ];
    maintainers = with lib.maintainers; [
      ImSapphire
      ShyAssassin
    ];
    teams = with lib.teams; [ xr ];
    platforms = lib.platforms.linux;
    broken = stdenv.hostPlatform.isAarch64 && withOpenVR;
    mainProgram = "wayvr";
  };
})
