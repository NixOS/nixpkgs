{
  stdenv,
  lib,
  autoreconfHook,
  fetchFromGitLab,
  file,
  glib,
  gnome,
  gtk3,
  gtk4,
  gettext,
  libnma,
  libnma-gtk4,
  libsecret,
  networkmanager,
  pkg-config,
  ppp,
  sstp,
  withGnome ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "NetworkManager-sstp";
  version = "1.3.3";
  name = "${finalAttrs.pname}${lib.optionalString withGnome "-gnome"}-${finalAttrs.version}";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    owner = "GNOME";
    repo = "network-manager-sstp";
    tag = "release-${finalAttrs.version}";
    hash = "sha256-kndEp68rPWZsqRdkyEQk0iysORUoD5zEot8FIa6Kdug=";
  };

  nativeBuildInputs = [
    autoreconfHook
    file
    gettext
    glib # for gdbus-codegen
    pkg-config
  ]
  ++ lib.optionals withGnome [
    gtk4 # for gtk4-builder-tool
  ];

  buildInputs = [
    glib
    sstp
    networkmanager
    ppp
  ]
  ++ lib.optionals withGnome [
    gtk3
    gtk4
    libsecret
    libnma
    libnma-gtk4
  ];

  postPatch = ''
    sed -i 's#/sbin/pppd#${ppp}/bin/pppd#' src/nm-sstp-service.c
    sed -i 's#/sbin/sstpc#${sstp}/bin/sstpc#' src/nm-sstp-service.c
  '';

  configureFlags = [
    "--with-gnome=${lib.boolToYesNo withGnome}"
    "--with-gtk4=${lib.boolToYesNo withGnome}"
    "--with-pppd-plugin-dir=$(out)/lib/pppd/2.5.0"
    "--enable-absolute-paths"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru = {
    updateScript = gnome.updateScript {
      packageName = finalAttrs.pname;
      attrPath = "networkmanager-sstp";
    };
    networkManagerPlugin = "VPN/nm-sstp-service.name";
  };

  meta = {
    description = "NetworkManager's sstp plugin";
    inherit (networkmanager.meta) maintainers teams platforms;
    license = lib.licenses.gpl2Plus;
  };
})
