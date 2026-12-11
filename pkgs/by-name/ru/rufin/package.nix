{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  cacert,
  cargo,
  cmake,
  glib,
  glib-networking,
  gettext,
  gst_all_1,
  gtk4,
  libadwaita,
  ninja,
  pkg-config,
  rustc,
  sqlite,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  sysprof,
  alsa-lib,
  libglvnd,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  sysprof,
  alsa-lib,
  libglvnd,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  wrapGAppsHook4,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rufin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.21.0";
=======
<<<<<<< HEAD
  version = "0.21.0";
=======
  version = "0.22.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.22.0";
=======
  version = "0.21.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rufin-app";
    repo = "rufin";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-p70VUwmU2QfkA3O1OLe4auE3mgAZ0PmFPxnmyg3Jmyc=";
=======
<<<<<<< HEAD
    hash = "sha256-p70VUwmU2QfkA3O1OLe4auE3mgAZ0PmFPxnmyg3Jmyc=";
=======
    hash = "sha256-S/sPoDTqBk3/gjciLC4zOuhtgNlSSG0ht76DoAwyHt0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-S/sPoDTqBk3/gjciLC4zOuhtgNlSSG0ht76DoAwyHt0=";
=======
    hash = "sha256-p70VUwmU2QfkA3O1OLe4auE3mgAZ0PmFPxnmyg3Jmyc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-MgL/Krdf6BcOpURmBsWaKjBvp1u4ioS1t/s+YgF1THE=";
=======
<<<<<<< HEAD
    hash = "sha256-MgL/Krdf6BcOpURmBsWaKjBvp1u4ioS1t/s+YgF1THE=";
=======
    hash = "sha256-kJF8IzxyPRDmDocH+D19gWSERcCErXijQSaKq9vIrkw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kJF8IzxyPRDmDocH+D19gWSERcCErXijQSaKq9vIrkw=";
=======
    hash = "sha256-MgL/Krdf6BcOpURmBsWaKjBvp1u4ioS1t/s+YgF1THE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  strictDeps = true;

  nativeBuildInputs = [
    cargo
    cmake
    gettext
    ninja
    pkg-config
    rustPlatform.cargoSetupHook
    rustc
    wrapGAppsHook4
  ];

  buildInputs = [
    aws-lc
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    alsa-lib
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    alsa-lib
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    glib
    glib-networking
    gtk4
    libadwaita
<<<<<<< HEAD
<<<<<<< HEAD
    sqlite
=======
<<<<<<< HEAD
    sqlite
=======
    libglvnd
    sqlite
    sysprof
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    libglvnd
    sqlite
    sysprof
=======
    sqlite
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ]
  ++ (with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
  ]);

  doCheck = false;

  env.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";

  cmakeFlags = [
    (lib.cmakeFeature "RUFIN_BUILD_IDENTITY" "stable")
    (lib.cmakeBool "RUFIN_CARGO_FROZEN" true)
  ];

  postInstall = ''
    substituteInPlace "$out/share/applications/app.rufin.rufin.desktop" \
      --replace-fail "Exec=rufin" "Exec=$out/bin/rufin"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --set-default RUFIN_LOCALEDIR "$out/share/locale"
      --set-default SSL_CERT_FILE "${cacert}/etc/ssl/certs/ca-bundle.crt"
    )
  '';

  meta = {
    description = "Native music player for Jellyfin, Navidrome/OpenSubsonic, Plex, and Emby servers;  local folders,  WebDAV including a direct Nextcloud browser login path, Samba and NAS shares";
    homepage = "https://github.com/rufin-app/rufin";
    changelog = "https://github.com/rufin-app/rufin/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      screwys
      Superredstone
    ];
    mainProgram = "rufin";
    platforms = lib.platforms.linux;
  };
})
