{
  lib,
  stdenv,
  fetchzip,
  rustPlatform,
  cargo,
  desktop-file-utils,
  gettext,
  glib,
  gtk4,
  libadwaita,
  meson,
  ninja,
  pkg-config,
  rustc,
  directoryListingUpdater,
  _experimental-update-script-combinators,
  common-updater-scripts,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phosh-file-selector";
  version = "0.2.1";

  src = fetchzip {
    url = "https://sources.phosh.mobi/releases/PhoshFileSelector/PhoshFileSelector-${finalAttrs.version}.tar.xz";
    hash = "sha256-d1c/MEL+uwL0PRurtVS/8hlo7a4eqcFYwekGPJU74Lc=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-ISDPLdElUxKC6hwaODX/NpX6SbYLKpNAWn2WX5BZpJ4=";
  };

  strictDeps = true;

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cargo
    desktop-file-utils
    gettext
    glib
    meson
    ninja
    pkg-config
    rustc
    rustPlatform.cargoSetupHook
  ];

  buildInputs = [
    gtk4
    libadwaita
  ];

  mesonFlags = [
    (lib.mesonOption "systemd_user_unit_dir" "${placeholder "out"}/lib/systemd/user")
    (lib.mesonBool "shared-lib" true)
    (lib.mesonBool "examples" false)
  ];

  passthru = {
    updateScript = _experimental-update-script-combinators.sequence [
      (directoryListingUpdater {
        pname = "PhoshFileSelector";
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
            update-source-version phosh-file-selector \
              --ignore-same-version \
              --source-key=cargoDeps.vendorStaging > /dev/null
          ''
        ];
        supportedFeatures = [ "silent" ];
      }
    ];
  };

  __structuredAttrs = true;

  meta = {
    description = "File chooser widget for Phosh";
    homepage = "https://gitlab.gnome.org/World/Phosh/pfs";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "pfs-open";
  };
})
