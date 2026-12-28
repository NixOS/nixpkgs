{
  buildGoModule,
  fetchFromGitHub,
  gdk-pixbuf,
  glib,
  gobject-introspection,
  gtk4,
  graphene,
  lib,
  libadwaita,
  nix-update-script,
  pkg-config,
  stdenvNoCC,
  wrapGAppsHook4,
}:
buildGoModule (finalAttrs: {
  pname = "wiiudownloader-unwrapped";
  version = "3.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Xpl0itU";
    repo = "WiiUDownloader";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7Fa65cOBK229HNkZHkILzLv+2ceF2Y4HUeqTBUMw2r0=";
  };

  vendorHash = "sha256-FiT+YvXdv291ACO85L3DEW5W8OK85hybVMAH6A2hCQI=";

  modRoot = "cmd/WiiUDownloader";

  buildInputs = [
    gdk-pixbuf
    glib
    gobject-introspection
    gtk4
    graphene
    libadwaita
  ];

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  postInstall = ''
    install -Dm644 ../../data/WiiUDownloader.svg $out/share/icons/hicolor/scalable/apps/WiiUDownloader.svg
  ''
  # darwin isn't case sensitive (usually), only do this on linux
  + lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
    ln -s $out/bin/WiiUDownloader $out/bin/wiiudownloader
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cross-platform Wii U NUS downloader for Windows, macOS & Linux";
    homepage = "https://github.com/Xpl0itU/WiiUDownloader";
    changelog = "https://github.com/Xpl0itU/WiiUDownloader/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      hughobrien
      poz
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "WiiUDownloader";
  };
})
