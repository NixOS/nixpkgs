{
  lib,
  stdenv,
  fetchzip,
  meson,
  ninja,
  pkg-config,
  python3,
  wayland-scanner,
  wrapGAppsHook3,
  libinput,
  gobject-introspection,
  mutter,
  gnome-desktop,
  glib,
  gtk3,
  json-glib,
  wayland,
  libdrm,
  libxkbcommon,
  wlroots_0_20,
  libxcb-wm,
  directoryListingUpdater,
  nixosTests,
  testers,
  gmobile,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phoc";
  version = "0.59.0";

  src = fetchzip {
    url = "https://sources.phosh.mobi/releases/phoc/phoc-${finalAttrs.version}.tar.xz";
    hash = "sha256-HKpjBm261eUkJH8ICOa795OUPu5QN6WPAp0zjfxf5qw=";
  };

  nativeBuildInputs = [
    gobject-introspection
    meson
    ninja
    pkg-config
    python3
    wayland-scanner
    wrapGAppsHook3
  ];

  buildInputs = [
    libdrm.dev
    libxkbcommon
    libinput
    glib
    gtk3
    gnome-desktop
    # For keybindings settings schemas
    mutter
    json-glib
    wayland
    finalAttrs.wlroots
    libxcb-wm
    gmobile
  ];

  mesonFlags = [ "-Dembed-wlroots=disabled" ];

  # Phoc needs its own wlroots patches (text-input-v3 version 2, layer-shell revert).
  # Keep in sync with diff_files in subprojects/wlroots.wrap.
  wlroots = wlroots_0_20.overrideAttrs (old: {
    patches =
      (old.patches or [ ])
      ++ map (p: "${finalAttrs.src}/subprojects/packagefiles/wlroots/${p}") [
        "text-input-v2/0001-text-input-v3-Introduce-version.patch"
        "text-input-v2/0002-text-input-Add-version-2-events.patch"
        "text-input-v2/0003-text-input-v3-Add-version-2-requests.patch"
        "text-input-v2/0004-text-input-v3-Bump-protocol-version-to-2.patch"
        "0001-Revert-layer-shell-error-on-0-dimension-without-anch.patch"
      ];
  });

  passthru = {
    tests.phosh = nixosTests.phosh;
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
    updateScript = directoryListingUpdater { pname = "phoc"; };
  };

  meta = {
    description = "Wayland compositor for mobile phones like the Librem 5";
    mainProgram = "phoc";
    homepage = "https://gitlab.gnome.org/World/Phosh/phoc";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      zhaofengli
      armelclo
      ungeskriptet
    ];
    platforms = lib.platforms.linux;
  };
})
