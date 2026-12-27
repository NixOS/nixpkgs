{
  lib,
  stdenv,
  fetchzip,
  autoreconfHook,
  libselinux,
  libuuid,
  pkg-config,
  lz4,
  lzo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "f2fs-tools";
  version = "1.17.0";

  src = fetchzip {
    url = "https://git.kernel.org/pub/scm/linux/kernel/git/jaegeuk/f2fs-tools.git/snapshot/f2fs-tools-${finalAttrs.version}.tar.gz";
    hash = "sha256-nqQH+XYlkPljwdzZQxdE8Cn2Wguscy4VHcm9V1rN0KA=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];
  buildInputs = [
    libselinux
    libuuid
    lz4
    lzo
  ];

  patches = [
    ./f2fs-tools-cross-fix.patch
  ];

  outputs = [
    "out"
    "man"
    "dev"
    "lib"
  ];

  enableParallelBuilding = true;

  meta = {
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/jaegeuk/f2fs-tools.git/";
    description = "Userland tools for the f2fs filesystem";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})
