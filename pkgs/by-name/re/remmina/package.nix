{
  lib,
  stdenv,
  fetchFromGitLab,
  bashNonInteractive,
  cmake,
  ninja,
  pkg-config,
  wrapGAppsHook3,
  curl,
  fuse3,
  desktopToDarwinBundle,
  glib,
  gtk3,
  gettext,
  libxkbfile,
  libx11,
  python3,
  freerdp,
  libssh,
  libgcrypt,
  gnutls,
  pcre2,
  libdbusmenu-gtk3,
  libappindicator,
  libvncserver,
  libpthread-stubs,
  libxdmcp,
  libxkbcommon,
  libsecret,
  libsoup_3,
  spice-protocol,
  spice-gtk,
  libepoxy,
  at-spi2-core,
  openssl,
  gsettings-desktop-schemas,
  json-glib,
  libsodium,
  harfbuzz,
  hicolor-icon-theme,
  wayland,
  # The themes here are soft dependencies; only icons are missing without them.
  adwaita-icon-theme,
  withLibsecret ? stdenv.hostPlatform.isLinux,
  withWebkitGtk ? false,
  webkitgtk_4_1,
  withVte ? true,
  vte,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "remmina";
  version = "1.4.44";

  src = fetchFromGitLab {
    owner = "Remmina";
    repo = "Remmina";
    rev = "v${finalAttrs.version}";
    hash = "sha256-3YSgr2yXKK2USsMXFshKmeVPdJLW9xXlaXPajZltM8Q=";
  };

  patches = [
    ./darwin-no-gdk-wayland-display.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    wrapGAppsHook3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
    hicolor-icon-theme # XDG_ICON_DIRS for the wrapper
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of remmina-file-wrapper and the external tools
    curl
    gsettings-desktop-schemas
    glib
    gtk3
    gettext
    libxkbfile
    libx11
    freerdp
    libssh
    libgcrypt
    gnutls
    pcre2
    libvncserver
    libpthread-stubs
    libxdmcp
    libxkbcommon
    libsoup_3
    spice-protocol
    spice-gtk
    libepoxy
    at-spi2-core
    openssl
    adwaita-icon-theme
    json-glib
    libsodium
    harfbuzz
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    fuse3
    libappindicator
    libdbusmenu-gtk3
    wayland
  ]
  ++ lib.optionals withLibsecret [ libsecret ]
  ++ lib.optionals withWebkitGtk [ webkitgtk_4_1 ]
  ++ lib.optionals withVte [ vte ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";

  cmakeFlags = [
    "-DWITH_FREERDP3=ON"
    "-DWITH_VTE=${if withVte then "ON" else "OFF"}"
    "-DWITH_TELEPATHY=OFF"
    "-DWITH_AVAHI=OFF"
    "-DWITH_LIBSECRET=${if withLibsecret then "ON" else "OFF"}"
    "-DWITH_WEBKIT2GTK=${if withWebkitGtk then "ON" else "OFF"}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "-DHAVE_LIBAPPINDICATOR=OFF"
    "-DWITH_CUPS=OFF"
    "-DWITH_ICON_CACHE=OFF"
    # Don't use system installed Python like on GitHub Actions runners
    "-DPYTHON_INCLUDE_DIR=${python3}/include/${python3.libPrefix}"
    "-DPYTHON_LIBRARY=${python3}/lib/libpython${python3.pythonVersion}${stdenv.hostPlatform.extensions.sharedLibrary}"
  ];

  dontWrapQtApps = true;

  preFixup = ''
    gappsWrapperArgs+=(
      --set-default SSL_CERT_DIR "/etc/ssl/certs/"
      --prefix LD_LIBRARY_PATH : "${libx11.out}/lib"
      ${lib.optionalString stdenv.hostPlatform.isDarwin ''
        --prefix XDG_DATA_DIRS : "$XDG_ICON_DIRS"
      ''}
      --prefix PATH : "${lib.makeBinPath [ python3 ]}"
    )
  '';

  meta = {
    license = lib.licenses.gpl2Plus;
    homepage = "https://gitlab.com/Remmina/Remmina";
    changelog = "https://gitlab.com/Remmina/Remmina/-/blob/master/CHANGELOG.md#${
      lib.replaceStrings [ "." ] [ "" ] finalAttrs.src.rev
    }";
    description = "Remote desktop client written in GTK";
    mainProgram = "remmina";
    maintainers = with lib.maintainers; [
      bbigras
      melsigl
      ryantm
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
