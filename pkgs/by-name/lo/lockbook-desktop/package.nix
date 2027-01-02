{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  gtk3,
  glib,
  gobject-introspection,
  gdk-pixbuf,
  libxkbcommon,
  vulkan-loader,
  wayland,
  makeDesktopItem,
  autoPatchelfHook,
  copyDesktopItems,
}:
let
  desc = "Private, polished note-taking platform";
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lockbook-desktop";
  version = "26.12.2";

  src = fetchFromGitHub {
    owner = "lockbook";
    repo = "lockbook";
    tag = finalAttrs.version;
    hash = "sha256-uIY5Gt/N7WW0OLbFShfetMyg+8fd46G41JkhtYFmOZ8=";
  };

  cargoHash = "sha256-hXFb4WqJRYReKQ5YeIO9Fp+b4dEq05ayugqqDMla46Q=";

  nativeBuildInputs = [
    pkg-config
    autoPatchelfHook
    copyDesktopItems
  ];

  buildInputs = [
    gtk3
    glib
    gobject-introspection
    gdk-pixbuf
  ];

  runtimeDependencies = [
    vulkan-loader
    libxkbcommon
    wayland
  ];

  doCheck = false; # there are no cli tests
  cargoBuildFlags = [
    "--package"
    "lockbook-desktop"
  ];

  desktopItems = makeDesktopItem {
    desktopName = "Lockbook";
    name = "lockbook-desktop";
    comment = desc;
    icon = "lockbook";
    exec = "lockbook-desktop %u";
    mimeTypes = [ "x-scheme-handler/lb" ];
    categories = [
      "Office"
      "Documentation"
      "Utility"
    ];
  };

  postInstall = ''
    install -D docs/graphics/logo.svg $out/share/icons/hicolor/scalable/apps/lockbook.svg
    install -Dm644 utils/dev/flatpak-package/net.lockbook.Lockbook.metainfo.xml -t $out/share/metainfo
  '';

  meta = {
    description = desc;
    longDescription = ''
      Write notes, sketch ideas, and store files in one secure place.
      Share seamlessly, keep data synced, and access it on any
      platform—even offline. Lockbook encrypts files so even we
      can’t see them, but don’t take our word for it:
      Lockbook is 100% open-source.
    '';
    homepage = "https://lockbook.net";
    license = lib.licenses.unlicense;
    platforms = lib.platforms.linux;
    changelog = "https://github.com/lockbook/lockbook/releases/tag/${finalAttrs.version}";
    maintainers = [ lib.maintainers.parth ];
  };
})
