{
  stdenv,
  lib,
  fetchurl,
  dev86,
  sharutils,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lilo";
  version = "24.2";
  src = fetchurl {
    url = "https://www.joonet.de/lilo/ftp/sources/lilo-${finalAttrs.version}.tar.gz";
    hash = "sha256-4VjxneRWDJNevgUHwht5v/F2GLkjDYB2/oxf/5/b1bE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    dev86
    sharutils
  ];

  # Shebangs of mkrescue and the kernel and initramfs hooks
  buildInputs = [ bashNonInteractive ];

  # Workaround build failure on -fno-common toolchains:
  #   ld: identify.o:(.bss+0x0): multiple definition of `identify';
  #     common.o:(.bss+0x160): first defined here
  # Without -std=gnu17, compilation fails with an error on incompatible pointer types
  env.NIX_CFLAGS_COMPILE = "-fcommon -std=gnu17";

  makeFlags = [
    "DESTDIR=${placeholder "out"}"
    "SBIN_DIR=/bin"
    "USRSBIN_DIR=/bin"
    "MAN_DIR=/share/man"
  ];

  meta = {
    homepage = "https://www.joonet.de/lilo/";
    description = "Linux bootloader";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ kaction ];
  };
})
