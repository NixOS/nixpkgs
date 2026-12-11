{
  lib,
  stdenv,
  fetchFromCodeberg,
  rustPlatform,

  # nativeBuildInputs
  cargo,
  desktop-file-utils,
  gettext,
  meson,
  ninja,
  pkg-config,
  python3,
  rustc,
  shared-mime-info,
  wrapGAppsHook4,

  # buildInputs
  gdk-pixbuf,
  graphene,
  gtk4,
  gtksourceview5,
  libadwaita,
  libspelling,
  openssl,
  pango,

  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "typesetter";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.16.8";
=======
<<<<<<< HEAD
  version = "0.16.8";
=======
  version = "0.17.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.17.0";
=======
  version = "0.16.8";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromCodeberg {
    owner = "haydn";
    repo = "typesetter";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-biovB5HQ7LdGco+5J5LK9jQPU5wE6U0qgOUB7HCEI3I=";
=======
<<<<<<< HEAD
    hash = "sha256-biovB5HQ7LdGco+5J5LK9jQPU5wE6U0qgOUB7HCEI3I=";
=======
    hash = "sha256-lRd4+A5FaGPsHh6bWPfxSAbb+E12Og9UqNex/R3LxQw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lRd4+A5FaGPsHh6bWPfxSAbb+E12Og9UqNex/R3LxQw=";
=======
    hash = "sha256-biovB5HQ7LdGco+5J5LK9jQPU5wE6U0qgOUB7HCEI3I=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-palaxwqWEaN+t2itGjK66CPihKQuGsmt3xoyA+tE1MI=";
=======
<<<<<<< HEAD
    hash = "sha256-palaxwqWEaN+t2itGjK66CPihKQuGsmt3xoyA+tE1MI=";
=======
    hash = "sha256-oHMUsvB6TKyMJjNJVzcyjQ2BT0stYDdk3j83KX8leTM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-oHMUsvB6TKyMJjNJVzcyjQ2BT0stYDdk3j83KX8leTM=";
=======
    hash = "sha256-palaxwqWEaN+t2itGjK66CPihKQuGsmt3xoyA+tE1MI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # Upstream does not install desktop/MIME files on darwin, so the corresponding post-install hooks
  # fail there
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace meson.build \
      --replace-fail \
        "update_desktop_database: true" \
        "update_desktop_database: false" \
      --replace-fail \
        "update_mime_database: true" \
        "update_mime_database: false"
  '';

  strictDeps = true;

  nativeBuildInputs = [
    cargo
    gettext # msgfmt
    meson
    ninja
    pkg-config
    python3
    rustPlatform.cargoSetupHook
    rustc
    shared-mime-info # update-mime-database
    wrapGAppsHook4
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    # Needed to install the desktop file on Linux
    desktop-file-utils
  ];

  buildInputs = [
    gdk-pixbuf
    graphene
    gtk4
    gtksourceview5
    libadwaita
    libspelling
    openssl
    pango
  ];

  env.OPENSSL_NO_VENDOR = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Minimalist, local-first Typst editor";
    homepage = "https://codeberg.org/haydn/typesetter";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    mainProgram = "typesetter";
  };
})
