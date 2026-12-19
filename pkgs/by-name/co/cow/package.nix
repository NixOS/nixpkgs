{
  lib,
  stdenv,
  fetchFromCodeberg,
  bison,
  cairo,
  flex,
  libbsd,
  libevent,
  libxkbcommon,
  libxml2,
  meson,
  ncurses,
  ninja,
  pango,
  pixman,
  pkg-config,
  lowdown,
  wayland,
  wayland-protocols,
  wayland-scanner,
  xwayland,

}:
stdenv.mkDerivation (finalAttrs: {
  pname = "cow";
  version = "0.4";

  src = fetchFromCodeberg {
    owner = "cow-wm";
    repo = "cow";
    tag = finalAttrs.version;
    hash = "sha256-SMAfFZJh4h2IxWgcYmhn+l4FTSWTKKCQ5QasVUMd5Bg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    cairo
    libbsd
    libevent
    libxkbcommon
    libxml2
    ncurses
    pango
    pixman
    wayland
    wayland-protocols
    wayland-scanner
    xwayland
  ];

  nativeBuildInputs = [
    bison
    flex
    lowdown
    meson
    ninja
    pkg-config
  ];

  meta = {
    description = "A stacking window manager using river as the compositor";
    homepage = "https://cow-wm.codeberg.page/cow/";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [
      dvn0
    ];
  };
})
