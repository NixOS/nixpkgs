{
  lib,
  stdenv,
  fetchzip,
  autoconf,
  automake,
  libtool,
  pkg-config,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libumem";
  version = "4.4.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://codeberg.org/gregburd/libumem/archive/v${finalAttrs.version}.tar.gz";
    hash = "sha256-ZljmygvwmB50e4GMQPW72C8x2MUT1fli8Py+OBYK7Pk=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    pkg-config
  ];

  preConfigure = ''
    ./autogen.sh
  '';

  enableParallelBuilding = true;

  postInstall = ''
    rm -f "$out"/lib/*.la
  '';

  doCheck = true;

  meta = {
    description = "Userspace slab memory allocator from Solaris/illumos";
    homepage = "https://codeberg.org/gregburd/libumem";
    license = lib.licenses.cddl;
    maintainers = with lib.maintainers; [ gburd ];
    platforms = lib.platforms.unix;
  };

  passthru.updateScript = nix-update-script { };
})
