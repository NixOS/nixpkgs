{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  libxkbcommon,
  wayland,
  vulkan-loader,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "photocraft";
  version = "0.23.1";

  src = fetchFromGitHub {
    owner = "storytold";
    repo = "photocraft";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EhyYkRRQBvVX6CbSJX8gk4UOi/zHlE/jgC8wYUfm0ew=";
  };

  cargoHash = "sha256-1L3JH41lUlbGF+Jq+XKb9t32EfvTdSpgd0GkkVPMg5E=";

  postPatch = ''
    # These three patches are unused ([[patch.unused]] in Cargo.lock), so they
    # aren't vendored and the offline build rejects them.
    sed -i '/^egui_demo_lib = /d; /^egui_inspection = /d; /^egui_system_font_provider = /d' Cargo.toml
  '';

  cargoBuildFlags = [
    "-p"
    "photocraft"
    "-p"
    "photocraft-cli"
  ];
  doCheck = false; # tests want external corpora

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  env.PHOTOCRAFT_BUILD_SHA = "v${finalAttrs.version}";

  postInstall = ''
    install -Dm644 packaging/linux/ai.storyteller.photocraft.desktop \
      $out/share/applications/ai.storyteller.photocraft.desktop
    install -Dm644 packaging/linux/ai.storyteller.photocraft.mime.xml \
      $out/share/mime/packages/ai.storyteller.photocraft.xml
    cp -r assets/app-icon/hicolor $out/share/icons/
  '';

  # winit/wgpu dlopen these at runtime
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libxkbcommon
        wayland
        vulkan-loader
        libGL
        libx11
        libxcb
        libxcursor
        libxi
        libxrandr
      ]
    } $out/bin/photocraft
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source, native image editor with PSD support";
    homepage = "https://github.com/storytold/photocraft";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "photocraft";
    maintainers = with lib.maintainers; [ rezadoz ];
    platforms = lib.platforms.linux;
  };
})
