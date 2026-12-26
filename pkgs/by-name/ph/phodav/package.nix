{
  stdenv,
  lib,
  fetchurl,
  gettext,
  pkg-config,
  libsoup_3,
  libxml2,
  meson,
  ninja,
  gnome,
  udevCheckHook,
  gi-docgen,
  gobject-introspection,
}:

stdenv.mkDerivation rec {
  pname = "phodav";
  version = "3.2";

  outputs = [
    "out"
    "dev"
    "lib"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/phodav/${version}/phodav-${version}.tar.xz";
    hash = "sha256-k8mTBmqzrr1bU5urnXMerEOru3UBCciV8VHKPHSl/II=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gettext
    pkg-config
    meson
    ninja
    udevCheckHook
    gi-docgen
    gobject-introspection
  ];

  buildInputs = [
    libsoup_3
    libxml2
  ];

  mesonFlags = [
    "-Davahi=disabled"
    "-Dlitmus=disabled"
    "-Dsystemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "-Dudevrulesdir=${placeholder "out"}/lib/udev/rules.d"
  ];

  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    NIX_CFLAGS_COMPILE = "-D_DARWIN_C_SOURCE";
  };

  passthru = {
    updateScript = gnome.updateScript {
      packageName = pname;
    };
  };

  meta = {
    description = "WebDav server implementation and library using libsoup";
    homepage = "https://gitlab.gnome.org/GNOME/phodav";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ wegank ];
    platforms = lib.platforms.unix;
  };
}
