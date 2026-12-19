{
  lib,
  rustPlatform,
  fetchFromGitHub,
  ryzenadj,
  libGL,
  libxkbcommon,
  wayland,
  vulkan-loader,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ryzen-power-manager";
  version = "2.3.3";

  src = fetchFromGitHub {
    owner = "iceyio";
    repo = "ryzen-power-manager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GOmebs3ZX0S9RQ+zoiogN6LyBbLDrgF28KbfYhQDqTw=";
  };

  cargoHash = "sha256-oUxXMU4m1lPf1Ejix2ZWgiOEHOmm1QEH7lpvRzUCo6s=";

  __structuredAttrs = true;

  # tdpd and tdp-gui look for ryzenadj where the upstream .deb and .rpm bundle it.
  # The units and the polkit action name /usr/bin.
  postPatch = ''
    substituteInPlace crates/tdp-core/src/lib.rs \
      --replace-fail '"/usr/libexec/ryzen-power-manager/ryzenadj"' '"${lib.getExe ryzenadj}"'
    substituteInPlace packaging/tdpd.service packaging/tdp-tray.service \
      packaging/io.github.iceyio.ryzen-power-manager.policy \
      --replace-fail /usr/bin/ $out/bin/
  '';

  postInstall = ''
    install -Dm644 packaging/tdpd.service -t $out/lib/systemd/system
    install -Dm644 packaging/tdp-tray.service -t $out/lib/systemd/user
    install -Dm644 packaging/config.toml -t $out/share/ryzen-power-manager
    # The NixOS module links it into /etc/xdg/autostart when the tray is enabled.
    install -Dm644 packaging/tdp-tray.desktop -t $out/share/ryzen-power-manager
    install -Dm644 packaging/tdp-gui.desktop -t $out/share/applications
    install -Dm644 packaging/io.github.iceyio.ryzen-power-manager.policy -t $out/share/polkit-1/actions
    install -Dm644 crates/tdp-tray/assets/ryzen-power-manager.png -t $out/share/icons/hicolor/256x256/apps
  '';

  # tdp-gui loads its windowing and graphics libraries at run time.
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        libxkbcommon
        wayland
        vulkan-loader
        libx11
        libxcursor
        libxi
        libxrandr
      ]
    } $out/bin/tdp-gui
  '';

  passthru.tests.nixos = nixosTests.ryzen-power-manager;

  meta = {
    description = "Power limits, tray and settings window for AMD Ryzen mobile APUs";
    homepage = "https://github.com/iceyio/ryzen-power-manager";
    changelog = "https://github.com/iceyio/ryzen-power-manager/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ iceyio ];
    mainProgram = "tdpctl";
    platforms = [ "x86_64-linux" ];
  };
})
