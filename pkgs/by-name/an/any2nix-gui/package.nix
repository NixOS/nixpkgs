{
  fetchFromTangled,
  gtk4,
  gtksourceview5,
  lib,
  libadwaita,
  nix-update-script,
  pkg-config,
  rustPlatform,
  wrapGAppsHook4,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "any2nix-gui";
  version = "0.1.4";
  __structuredAttrs = true;
  src = fetchFromTangled {
    did = "did:plc:6apx5fp53feyw3wp45cs3qm3";
    tag = "${finalAttrs.pname}-v${finalAttrs.version}";
    hash = "sha256-nL07U3D3TS6gz1/yRVrk7Zb7hHdDEB4vVBuRHLlA2xo=";
  };
  cargoHash = "sha256-hkk5gnRl+H/RxrbTAouqDqZhv8yttbWXwFD/F01JdIg=";
  buildAndTestSubdir = "any2nix-gui";
  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];
  buildInputs = [
    gtk4
    gtksourceview5
    libadwaita
  ];
  postInstall = ''
    install -Dm644 any2nix-gui/data/dev.gs-101.any2nix.desktop $out/share/applications/dev.gs-101.any2nix.desktop
    install -Dm644 any2nix-gui/assets/img/any2nix.svg $out/share/icons/hicolor/scalable/apps/dev.gs-101.any2nix.svg
  '';
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=${finalAttrs.pname}-v(.*)" ];
  };
  meta = {
    description = "Graphical interface for translating from various formats to Nix";
    homepage = "https://tangled.org/gs-101.dev/any2nix";
    changelog = "https://tangled.org/gs-101.dev/any2nix/tags/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      gpl3Plus
    ];
    mainProgram = "any2nix-gui";
    maintainers = with lib.maintainers; [
      gs-101
    ];
  };
})
