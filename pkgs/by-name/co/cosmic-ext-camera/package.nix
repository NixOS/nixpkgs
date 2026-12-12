{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  libcosmicAppHook,
  just,
  pkg-config,
  cmake,
  nasm,
  python3,
  libcamera,
  dav1d,
  gst_all_1,
  pipewire,
  libxkbcommon,
  wayland,
  libinput,
  udev,
  seatd,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cosmic-ext-camera";
  version = "1.12.0";

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-camera";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Y8ACQDM+8OxJWCnM3eCA1TrQhwFaIIO6GDJA/IyJrvs=";
  };

  cargoHash = "sha256-0hcl7IvQ9ncidm1+hEt6TZ3mcvqohVR+8+6R0chzNaM=";

  separateDebugInfo = true;
  __structuredAttrs = true;

  # The test binary needs a renderer it does not have here.
  doCheck = false;

  nativeBuildInputs = [
    libcosmicAppHook
    just
    pkg-config
    cmake
    nasm
    python3
    rustPlatform.bindgenHook
    wayland
  ];

  buildInputs = [
    libcamera
    dav1d
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    pipewire
    libxkbcommon
    libinput
    udev
    seatd
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/camera"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Camera application for the COSMIC desktop environment";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-camera";
    changelog = "https://github.com/cosmic-ext-orbit/cosmic-ext-camera/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.sergioia-dev ];
    mainProgram = "camera";
    platforms = lib.platforms.linux;
  };
})
