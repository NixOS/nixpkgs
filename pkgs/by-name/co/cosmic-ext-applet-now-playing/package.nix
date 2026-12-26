{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchpatch,
  just,
  libcosmicAppHook,
  dbus,
  libxkbcommon,
  wayland,
  vulkan-loader,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cosmic-ext-applet-now-playing";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "cosmic-utils";
    repo = "cosmic-ext-applet-now-playing";
    tag = "v${finalAttrs.version}";
    hash = "sha256-itvWz4c4xLuGfZbIFEgmWpLoe/NVotVoxTjtWfnj5eQ=";
  };

  cargoHash = "sha256-4Kpkcvt+X1sUijPAhqNiqwpBucZgLG25ovw/X0TyVOc=";

  nativeBuildInputs = [
    just
    libcosmicAppHook
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    dbus
    libxkbcommon
    wayland
    vulkan-loader
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/cosmic-ext-applet-now-playing"
  ];

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    changelog = "https://github.com/cosmic-utils/cosmic-ext-applet-now-playing/releases/tag/v0.2.1";
    description = "A small COSMIC panel applet that shows what is currently playing via MPRIS.";
    homepage = "https://github.com/cosmic-utils/cosmic-ext-applet-now-playing";
    license = lib.licenses.gpl3Only;
    mainProgram = "cosmic-ext-applet-now-playing";
    maintainers = with lib.maintainers; [ EllieBytes ];
    platforms = lib.platforms.linux;
  };
})
