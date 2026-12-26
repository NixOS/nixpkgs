{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  alsa-lib,
  fontconfig,
  freetype,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  udev,
  vulkan-loader,
  wayland,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "horizon-launcher-unwrapped";
  version = "0.2.109";

  src = fetchFromGitHub {
    owner = "horizon-rust";
    repo = "horizon";
    tag = "launcher@${finalAttrs.version}";
    hash = "sha256-2zNEth+uompk8LiirrQgumAMOwumMzzFkSyoE0RZCCU=";
  };

  # The launcher is its own Cargo workspace inside the game's repository and
  # depends on crates from ../crates by path.
  cargoRoot = "launcher";
  buildAndTestSubdir = "launcher";
  cargoHash = "sha256-1vQAE/6eWh0nUghMjUboQ8vKmAeZSs09jfxzpfadDIw=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    libx11
    libxcb
    libxkbcommon
    udev
    vulkan-loader
    wayland
  ];

  env = {
    # Upstream's release workflow stamps the version from the tag; Cargo.toml
    # stays at 0.2.0. Without these the launcher reports 0.2.0 and always
    # believes an update is pending.
    HORIZON_LAUNCHER_VERSION = finalAttrs.version;
    HORIZON_LAUNCHER_TAG = "launcher@${finalAttrs.version}";
  };

  # GPUI (wgpu, winit) opens these with dlopen, so the linker never records them.
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libx11
        libxcb
        libxcursor
        libxi
        libxkbcommon
        libxrandr
        vulkan-loader
        wayland
      ]
    } $out/bin/horizon-launcher
  '';

  # The test suite spawns the launcher with fresh homes, needs network access
  # and a GPU-backed window for the GPUI layout tests.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=launcher@(.*)" ];
  };

  meta = {
    description = "Launcher for Horizon, Minecraft: Java Edition rewritten in Rust (without FHS environment)";
    homepage = "https://playhorizon.dev";
    downloadPage = "https://github.com/horizon-rust/horizon/releases";
    changelog = "https://github.com/horizon-rust/horizon/releases/tag/launcher@${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [ al1h3n ];
    mainProgram = "horizon-launcher";
    platforms = [ "x86_64-linux" ];
  };
})
