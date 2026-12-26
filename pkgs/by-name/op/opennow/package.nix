{
  lib,
  stdenv,
  fetchFromGitHub,
  symlinkJoin,
  rustPlatform,
  nix-update-script,

  # nativeBuildInputs
  cargo,
  cmake,
  nasm,
  pkg-config,
  qt6,
  rustc,
  wayland-scanner,

  # buildInputs
  aws-lc,
  dbus,
  ffmpeg-headless,
  libdrm,
  libopus,
  libva,
  SDL2,
  sdl3,
  udev,
  vulkan-headers,
  vulkan-loader,
  wayland,
  wayland-protocols,

  # runtime
  addDriverRunpath,
  alsa-lib,
  libx11,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  pipewire,
}:

let
  # Upstream builds its own FFmpeg with this fix. Without it, HEVC streams that
  # use long-term reference pictures are corrupted when decoded through Vulkan.
  ffmpeg' =
    src:
    ffmpeg-headless.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        "${src}/native/opennow-streamer/vendor/ffmpeg-sys-next/patches/common/0001-vulkan-hevc-long-term-reference-flag.patch"
      ];
    });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "opennow";
  version = "1.0.8";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "OpenCloudGaming";
    repo = "OpenNOW";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mGteZX4vfjHPOdebyzz2GuuW+cjhdLiwMzJ8GpisQek=";
  };

  streamerCargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src;
    name = "opennow-streamer-${finalAttrs.version}";
    cargoRoot = "native/opennow-streamer";
    hash = "sha256-C+7pbqtY3UbPQIdraiNJiWquSQtbcSBRJrIBY8BozTQ=";
  };

  coreCargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src;
    name = "opennow-core-${finalAttrs.version}";
    cargoRoot = "native/opennow-core";
    hash = "sha256-hsXu1vLA05ueZT9jToNzv6X1Ba1k7Nf+3Cvme6GwnRA=";
  };

  # CMake builds two independent Cargo workspaces. The streamer has to come
  # first: its Cargo.lock is the one checked by cargoSetupHook (see cargoRoot),
  # and its config also covers the git dependency that the core doesn't have.
  cargoDeps = symlinkJoin {
    name = "opennow-${finalAttrs.version}-vendor";
    paths = [
      finalAttrs.streamerCargoDeps
      finalAttrs.coreCargoDeps
    ];
  };
  cargoRoot = "native/opennow-streamer";

  postPatch = ''
    # Use the system FFmpeg, SDL2 and Opus, as upstream already does on FreeBSD
    substituteInPlace opennow-qt/cmake/NativeRuntime.cmake \
      --replace-fail "linux-ffmpeg-bundled,linux-vaapi" "linux-ffmpeg,linux-vaapi"
    substituteInPlace native/opennow-streamer/crates/opennow-streamer-platform/Cargo.toml \
      --replace-fail 'features = ["bundled", "static-link"]' 'features = ["use-pkgconfig"]'
    substituteInPlace native/opennow-streamer/Cargo.toml \
      --replace-fail 'audiopus_sys = { version = "0.2.2", features = ["static"] }' 'audiopus_sys = "0.2.2"'

    # Disable the self-updater, which would otherwise offer the Debian package
    substituteInPlace native/opennow-core/src/update_apply/mod.rs \
      --replace-fail \
        'pub fn external_update_message() -> Option<&'"'"'static str> {
        if cfg!(target_os = "freebsd") {' \
        'pub fn external_update_message() -> Option<&'"'"'static str> {
        if true {' \
      --replace-fail \
        'OpenNOW is managed by the FreeBSD package system. Update it with `pkg upgrade` or by rebuilding the port, then restart OpenNOW.' \
        'OpenNOW is managed by Nix. Update it through your Nix configuration or profile, then restart OpenNOW.'
  '';

  cmakeDir = "../opennow-qt";

  nativeBuildInputs = [
    cargo
    cmake
    nasm
    pkg-config
    qt6.qtshadertools
    qt6.wrapQtAppsHook
    rustPlatform.bindgenHook
    rustPlatform.cargoSetupHook
    rustc
    wayland-scanner
  ];

  buildInputs = [
    aws-lc
    dbus
    (ffmpeg' finalAttrs.src)
    libdrm
    libopus
    libva
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtshadertools
    qt6.qtsvg
    qt6.qtwayland
    SDL2
    sdl3
    udev
    vulkan-headers
    vulkan-loader
    wayland
    wayland-protocols
  ];

  # Only the main executable uses Qt
  dontWrapQtApps = true;

  # The libraries below are loaded with dlopen. This has to happen after
  # fixupPhase has shrunk the RPATHs. pw-dump is used to list audio devices.
  postFixup = ''
    for file in $out/bin/opennow-{qt,streamer} $out/lib/libopennow_streamer_ffi.so; do
      patchelf --add-rpath ${
        lib.makeLibraryPath [
          alsa-lib
          libdrm
          libopus
          libva
          libx11
          libxcursor
          libxext
          libxfixes
          libxi
          vulkan-loader
        ]
      }:${addDriverRunpath.driverLink}/lib "$file"
    done
    wrapQtApp $out/bin/opennow-qt \
      --suffix PATH : ${lib.makeBinPath [ pipewire ]}
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex=^v([0-9.]+)$"
      "--custom-dep=streamerCargoDeps"
      "--custom-dep=coreCargoDeps"
    ];
  };

  meta = {
    description = "Open-source desktop client for GeForce NOW";
    homepage = "https://github.com/OpenCloudGaming/OpenNOW";
    changelog = "https://github.com/OpenCloudGaming/OpenNOW/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ payaops ];
    mainProgram = "opennow-qt";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
