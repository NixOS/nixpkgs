{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  versionCheckHook,
  nix-update-script,
  fontconfig,
  freetype,
  libxkbcommon,
  libx11,
  libxcb,
  wayland,
  vulkan-loader,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nmrs-gui";
  version = "2.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "freedesktop-rs";
    repo = "nmrs-gui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8zk6Okdhj5q5B6OB7Q1qH835f/BVsJCuIOz8Rx59nh8=";
  };

  cargoHash = "sha256-8YdnwWUWxKY8rT3Pje12AsXjDGKSPNTYTKbZPjMugLw=";

  postPatch = ''
    rm rust-toolchain.toml
  '';

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    fontconfig
    freetype
    libxkbcommon
    libx11
    libxcb
    wayland
    vulkan-loader
  ];

  postInstall = ''
    install -Dm644 nmrs.desktop -t $out/share/applications
    install -Dm644 assets/nmrs.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 nmrs-tray.service -t $out/lib/systemd/user
    substituteInPlace $out/lib/systemd/user/nmrs-tray.service \
      --replace-fail /usr/bin/nmrs-gui $out/bin/nmrs-gui
  '';

  # These are dlopen()ed at runtime
  postFixup = ''
    patchelf $out/bin/nmrs-gui \
      --add-rpath ${lib.makeLibraryPath finalAttrs.buildInputs} \
      --add-needed libvulkan.so.1 \
      --add-needed libwayland-client.so.0 \
      --add-needed libwayland-egl.so.1
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Wayland friendly Rust frontend for NetworkManager";
    homepage = "https://github.com/freedesktop-rs/nmrs-gui";
    changelog = "https://github.com/freedesktop-rs/nmrs-gui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ johnrtitor ];
    mainProgram = "nmrs-gui";
  };
})
