{
  fetchurl,
  lib,
  stdenv,
  replaceVars,
  meson,
  ninja,
  pkg-config,
  gnome,
  gobject-introspection,
  glib,
  gsettings-desktop-schemas,
  gnome-desktop,
  gnome-settings-daemon,
  gnome-shell,
  dbus,
  xmlto,
  docbook-xsl-nons,
  docbook_xml_dtd_45,
  libxslt,
  gettext,
  systemdLibs,
  gnome-session-ctl,
  wrapGAppsNoGuiHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gnome-session";
  # Also bump ../gnome-session-ctl/package.nix when bumping major version.
  version = "51.0";

  outputs = [
    "out"
    "sessions"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/gnome-session/${lib.versions.major finalAttrs.version}/gnome-session-${finalAttrs.version}.tar.xz";
    hash = "sha256-UZXE9gVCqVOrbr0ojzeFuOd0YpLYwWfgyZ01NDihhNE=";
  };

  patches = [
    # https://github.com/NixOS/nixpkgs/pull/48517
    ./nixos_set_environment_done.patch
  ];

  nativeBuildInputs = [
    gobject-introspection.setupHook
    meson
    ninja
    pkg-config
    gettext
    xmlto
    libxslt
    docbook-xsl-nons
    docbook_xml_dtd_45
    dbus # for DTD
    wrapGAppsNoGuiHook
  ];

  buildInputs = [
    glib
    gnome-desktop
    gnome-settings-daemon
    gsettings-desktop-schemas
    systemdLibs
  ];

  postPatch = ''
    # Use our provided `gnome-session-ctl`
    original="@libexecdir@/gnome-session-ctl"
    replacement="${gnome-session-ctl}/libexec/gnome-session-ctl"

    find data/ -type f -name "*.service.in" -exec sed -i \
      -e s,$original,$replacement,g \
      {} +
  '';

  # We move the GNOME sessions to another output since gnome-session is a dependency of
  # GDM itself. If we do not hide them, it will show broken GNOME sessions when GDM is
  # enabled without proper GNOME installation.
  postInstall = ''
    mkdir $sessions
    moveToOutput share/wayland-sessions "$sessions"

    # Our provided one is being used
    rm -rf $out/libexec/gnome-session-ctl
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix XDG_DATA_DIRS : "${gnome-shell}/share"
      --suffix XDG_CONFIG_DIRS : "${gnome-settings-daemon}/etc/xdg"
      # xdp-desktop-portal.service doesn't seem to load the
      # Phosh portal when `/run/current-system/sw/share` is at
      # the end of $XDG_DATA_DIRS. (Bug?)
      --prefix XDG_DATA_DIRS : "/run/current-system/sw/share"
    )
  '';

  separateDebugInfo = true;

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "gnome-session";
    };
    providedSessions = [
      "gnome"
    ];
  };

  meta = {
    description = "GNOME session manager";
    homepage = "https://gitlab.gnome.org/GNOME/gnome-session";
    changelog = "https://gitlab.gnome.org/GNOME/gnome-session/-/blob/${finalAttrs.version}/NEWS?ref_type=tags";
    license = lib.licenses.gpl2Plus;
    teams = [ lib.teams.gnome ];
    platforms = lib.platforms.linux;
  };
})
