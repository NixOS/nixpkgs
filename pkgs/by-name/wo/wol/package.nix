{
  lib,
  stdenv,
  fetchurl,
  autoreconfHook,
  bashNonInteractive,
  libintl,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wol";
  version = "0.7.1";

  src = fetchurl {
    url = "mirror://sourceforge/wake-on-lan/wol-${finalAttrs.version}.tar.gz";
    sha256 = "08i6l5lr14mh4n3qbmx6kyx7vjqvzdnh3j9yfvgjppqik2dnq270";
  };

  patches = [
    ./gcc-14.patch
    ./gcc-15.patch
    ./macos-10_7-getline.patch
  ];

  env = lib.optionalAttrs stdenv.cc.isClang {
    # wol's bundled gettext sources do not compile as gnu23 with clang.
    NIX_CFLAGS_COMPILE = "-std=gnu17";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    perl # for pod2man in order to get a manpage
    autoreconfHook # for the patch
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of wol-bootptab and wol-dhcpdconf
    libintl # NLS where libc has no gettext
  ];

  enableParallelBuilding = true;

  meta = {
    description = "Implements Wake On LAN functionality in a small program";
    homepage = "https://sourceforge.net/projects/wake-on-lan/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ makefu ];
    mainProgram = "wol";
    platforms = lib.platforms.unix;
  };
})
