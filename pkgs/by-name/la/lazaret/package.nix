{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitea,
  pkg-config,
  glib,
  wrapGAppsHook4,
  gtk4,
  libadwaita,
  systemdLibs,
  sqlite,
  dconf,
  adwaita-icon-theme,
  hicolor-icon-theme,
  cacert,
  nixosTests,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lazaret";
  version = "0.5.0-unstable-2026-12-21";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "wvhulle";
    repo = "lazaret";
    rev = "f16ca1eee9fe3e191f9a207f11aec31073b09aad";
    hash = "sha256-LRghliODX0OOnrlDKsxO5n4YCxDmCxWnryZYixqB/pg=";
  };

  cargoHash = "sha256-7CHhPxbuIgDzK0/7o/Tn3PC+p3Ofe9u0nUvb3054czA=";

  cargoBuildFlags = [
    "--package"
    "lazaret"
    "--package"
    "lazaret-clamav-admin"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    glib
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
    systemdLibs
    sqlite
    adwaita-icon-theme
    dconf
  ];

  env.LIBSQLITE3_SYS_USE_PKG_CONFIG = true;

  nativeCheckInputs = [ cacert ];

  dontCargoInstall = true;

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "CARGO_TARGET_DIR=target/${stdenv.hostPlatform.rust.cargoShortTarget}"
  ];

  installTargets = [
    "install-binary"
    "install-data"
    "install-clamav-admin"
  ];

  dontWrapGApps = true;

  preFixup = ''
    gappsWrapperArgs+=(--prefix XDG_DATA_DIRS : "$out/share:${
      lib.makeSearchPath "share" [
        adwaita-icon-theme
        hicolor-icon-theme
      ]
    }")
  '';

  postFixup = ''
    wrapGApp "$out/bin/lazaret"
  '';

  passthru = {
    tests.nixos = nixosTests.lazaret;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "GTK desktop front-end for the ClamAV installed on the host";
    homepage = "https://lazaret.app";
    changelog = "https://codeberg.org/wvhulle/lazaret/src/commit/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ wvhulle ];
    mainProgram = "lazaret";
    platforms = lib.platforms.linux;
  };
})
