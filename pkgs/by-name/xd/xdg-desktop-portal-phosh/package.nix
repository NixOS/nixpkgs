{
  stdenv,
  lib,
  fetchurl,
  gnome-desktop,
  libadwaita,
  meson,
  ninja,
  pkg-config,
  xdg-desktop-portal,
  rustc,
  desktop-file-utils,
  cargo,
  docutils,
  glib,
  rustPlatform,
  gettext,
  phosh-file-selector,
  common-updater-scripts,
  directoryListingUpdater,
  _experimental-update-script-combinators,
  symlinkJoin,
  wrapGAppsHook4,
  nixosTests,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xdg-desktop-portal-phosh";
  version = "0.59.0";

  src = fetchurl {
    url = "https://sources.phosh.mobi/releases/xdg-desktop-portal-phosh/xdg-desktop-portal-phosh-${finalAttrs.version}.tar.xz";
    hash = "sha256-ckM1k6nWFlh2X7bGJAQDdlxqwZqDVz8j12z9jDNbkdE=";
  };

  # TODO: Drop `phosh-file-selector.cargoDeps` once pfs is available as a crate
  cargoDeps = symlinkJoin {
    name = "${finalAttrs.pname}-${finalAttrs.version}-vendor";
    paths = [
      finalAttrs.cargoDepsPortal
      phosh-file-selector.cargoDeps
    ];
  };

  cargoDepsPortal = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-MxdJQy/ABawFWqAsM57GQA03Ki2yaq/yh6F96yi3OrQ=";
  };

  # TODO: Drop `postPatch` once pfs is available as a crate
  postPatch = ''
    cp -rf ${phosh-file-selector.src} subprojects/pfs
    chmod +w -R subprojects/pfs # Allow patches for subprojects to work
  '';

  outputs = [
    "out"
    "man"
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    rustc
    desktop-file-utils
    cargo
    docutils
    rustPlatform.cargoSetupHook
    gettext
    glib
    wrapGAppsHook4
  ];

  buildInputs = [
    libadwaita
    gnome-desktop
    xdg-desktop-portal
  ];

  strictDeps = true;

  passthru = {
    tests = {
      inherit (nixosTests) phosh;
    };
    updateScript = _experimental-update-script-combinators.sequence [
      (directoryListingUpdater {
        pname = "xdg-desktop-portal-phosh";
      })
      {
        command = [
          "sh"
          "-c"
          ''
            PATH=${
              lib.makeBinPath [
                common-updater-scripts
              ]
            }
            update-source-version xdg-desktop-portal-phosh \
              --ignore-same-version \
              --source-key=cargoDepsPortal.vendorStaging > /dev/null
          ''
        ];
        supportedFeatures = [ "silent" ];
      }
    ];
  };

  meta = {
    description = "A backend implementation for xdg-desktop-portal that is using GTK/GNOME/Phosh to provide interfaces that aren't provided by the GTK portal";
    homepage = "https://gitlab.gnome.org/World/Phosh/xdg-desktop-portal-phosh";
    changelog = "https://gitlab.gnome.org/World/Phosh/xdg-desktop-portal-phosh/-/blob/main/NEWS";
    maintainers = with lib.maintainers; [
      armelclo
      ungeskriptet
    ];
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl3Only;
  };
})
