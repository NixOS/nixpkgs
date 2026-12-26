{
  lib,
  stdenv,
  fetchurl,
  rustPlatform,
  aws-lc,
  cargo,
  common-updater-scripts,
  desktop-file-utils,
  directoryListingUpdater,
  _experimental-update-script-combinators,
  gettext,
  gtk4,
  meson,
  ninja,
  pkg-config,
  rustc,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "phosh-session-services";
  version = "0.3.0";

  src = fetchurl {
    url = "https://sources.phosh.mobi/releases/phosh-session-services/phosh-session-services-${finalAttrs.version}.tar.xz";
    hash = "sha256-lgJrN40ojeFsJDKY7p7bGzBoBpRQZjpEEy+AewNTeq0=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-fpLSZFRIN3Ch2JojcR1XBBBmR4M6eylS0rAlUCvmVPw=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cargo
    desktop-file-utils
    gettext
    gtk4
    meson
    ninja
    pkg-config
    rustc
    rustPlatform.cargoSetupHook
  ];

  buildInputs = [
    aws-lc
  ];

  mesonFlags = [
    (lib.mesonOption "systemd_user_unit_dir" "${placeholder "out"}/lib/systemd/user")
  ];

  passthru = {
    updateScript = _experimental-update-script-combinators.sequence [
      (directoryListingUpdater {
        pname = "phosh-session-services";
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
            update-source-version phosh-session-services \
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
    description = "Various Rust based services for Phosh's session";
    homepage = "https://gitlab.gnome.org/World/Phosh/phosh-session-services";
    changelog = "https://gitlab.gnome.org/World/Phosh/phosh-session-services/-/releases/v${finalAttrs.version}";
    license = with lib.licenses; [ gpl3Plus ];
    maintainers = with lib.maintainers; [ ungeskriptet ];
  };
})
