{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  wrapGAppsHook4,
  desktop-file-utils,
  gtk4,
  libadwaita,
  libopus,
  pipewire,
  adwaita-icon-theme,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "brabbel";
  version = "0.2.4";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "devfbe";
    repo = "brabbel";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KkRcXXTgug/VVWA/9ZbljsOf6Hopn+UvlcVMf25OAn8=";
  };

  cargoHash = "sha256-xWMIa1SY6PoBkroU6Uf7YIlhCC0Xgoe4xJCExBpJ9Ro=";

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
    wrapGAppsHook4
    desktop-file-utils
  ];

  buildInputs = [
    gtk4
    libadwaita
    libopus
    pipewire
    adwaita-icon-theme
  ];

  postInstall = ''
    install -Dm644 data/io.github.devfbe.Brabbel.desktop -t $out/share/applications
    install -Dm644 data/io.github.devfbe.Brabbel.metainfo.xml -t $out/share/metainfo
    cp -r data/icons $out/share/icons
    desktop-file-validate $out/share/applications/*.desktop
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Mumble client for the Linux desktop";
    homepage = "https://github.com/devfbe/brabbel";
    changelog = "https://github.com/devfbe/brabbel/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ devfbe ];
    mainProgram = "brabbel";
    platforms = lib.platforms.linux;
  };
})
