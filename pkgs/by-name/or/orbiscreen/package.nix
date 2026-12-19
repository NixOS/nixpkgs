{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  cmake,
  qt6,
  gst_all_1,
  libxkbcommon,
  wayland,
  wayland-protocols,
  libGL,
  libdrm,
  pipewire,
  pulseaudio,
  makeWrapper,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "orbiscreen";
  version = "0.53.4";

  src = fetchFromGitHub {
    owner = "shadow-x78";
    repo = "orbiscreen";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NwpksH2vgrpccaYW2F1R6V8cfIzkMtlKYUaNnw7w+IU=";
  };

  __structuredAttrs = true;

  cargoHash = "sha256-J5Sx9hACnB28EjqU9SWitPopoRFvPc0nTwe6Yxe9tv8=";

  nativeBuildInputs = [
    pkg-config
    cmake
    makeWrapper
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    libxkbcommon
    wayland
    wayland-protocols
    libGL
    libdrm
    pipewire
    pulseaudio
    qt6.qtbase
    qt6.qtwayland
  ];

  buildPhase = ''
    runHook preBuild
    cargo build --release --workspace --locked
    cmake -S gui -B build-gui -DCMAKE_BUILD_TYPE=Release
    cmake --build build-gui -j"$NIX_BUILD_CORES"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 target/release/orbiscreen "$out/bin/orbiscreen"
    install -Dm755 build-gui/orbiscreen-gui "$out/bin/orbiscreen-gui"

    scripts/stage-web-client.sh "$out/share/orbiscreen/client"

    install -Dm644 data/com.orbiscreen.host.desktop "$out/share/applications/com.orbiscreen.host.desktop"
    install -Dm644 data/com.orbiscreen.host.metainfo.xml \
      "$out/share/metainfo/com.orbiscreen.host.metainfo.xml"
    install -Dm644 data/orbiscreen.svg "$out/share/icons/hicolor/scalable/apps/orbiscreen.svg"
    for size in 16 22 24 32 48 64 128 256 512; do
      install -Dm644 "gui/icons/''${size}x''${size}.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/orbiscreen.png"
      ln -sf orbiscreen.png "$out/share/icons/hicolor/''${size}x''${size}/apps/orbiscreen-gui.png"
    done
    ln -sf orbiscreen.svg "$out/share/icons/hicolor/scalable/apps/orbiscreen-gui.svg"
    install -Dm644 data/99-orbiscreen-usb.rules "$out/lib/udev/rules.d/99-orbiscreen-usb.rules"
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/orbiscreen" \
      --set ORBISCREEN_CLIENT_DIR "$out/share/orbiscreen/client" \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : "${
        lib.makeSearchPath "lib/gstreamer-1.0" [
          gst_all_1.gstreamer
          gst_all_1.gst-plugins-base
          gst_all_1.gst-plugins-good
          gst_all_1.gst-plugins-bad
          gst_all_1.gst-plugins-ugly
          gst_all_1.gst-libav
        ]
      }"
  '';

  qtWrapperArgs = [
    "--set"
    "ORBISCREEN_CLIENT_DIR"
    "$out/share/orbiscreen/client"
  ];

  # Tests need live DRM/EVDI/uinput/display and socket resources; upstream CI runs them.
  doCheck = false;

  meta = {
    description = "Turn Android devices into high-performance secondary monitors for Linux";
    homepage = "https://orbiscreen.com";
    changelog = "https://github.com/shadow-x78/orbiscreen/releases";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.shadow-x78 ];
    platforms = lib.platforms.linux;
    mainProgram = "orbiscreen-gui";
  };
})
