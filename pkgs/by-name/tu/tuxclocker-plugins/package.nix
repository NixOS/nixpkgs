{
  stdenv,
  boost,
  gettext,
  libdrm,
  meson,
  ninja,
  openssl,
  pkg-config,
  python3,
  tuxclocker,
}:

stdenv.mkDerivation {
  inherit (tuxclocker) src version meta;

  pname = "tuxclocker-plugins";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gettext
    meson
    ninja
    pkg-config
    (python3.withPackages (p: [ p.hwdata ]))
  ];

  buildInputs = [
    boost
    libdrm
    openssl
    # Embedded libpython of the AMD plugin
    (python3.withPackages (p: [ p.hwdata ]))
  ];

  mesonFlags = [
    "-Ddaemon=false"
    "-Dgui=false"
    "-Drequire-amd=true"
    "-Drequire-python-hwdata=true"
  ];
}
