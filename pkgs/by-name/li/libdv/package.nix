{
  lib,
  stdenv,
  fetchurl,
  popt,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libdv";
  version = "1.0.0";

  src = fetchurl {
    url = "mirror://sourceforge/libdv/libdv-${finalAttrs.version}.tar.gz";
    hash = "sha256-owVzQDOpwlVBpZ6N0cJUQJlTJp6nxxDDnlQL2IUzibo=";
  };

  # Disable priority scheduling on Darwin because it doesn’t support sched_setscheduler.
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace encodedv/dvconnect.c \
      --replace-fail '#ifdef _SC_PRIORITY_SCHEDULING' '#if 0'
  '';

  configureFlags = [
    "--disable-asm"
    "--disable-sdl"
    "--disable-gtk"
    "--disable-xv"
    "--disable-gprof"
  ];

  buildInputs = [ popt ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Software decoder for DV format video, as defined by the IEC 61834 and SMPTE 314M standards";
    homepage = "https://sourceforge.net/projects/libdv/";
    license = lib.licenses.lgpl21Plus;
    pkgConfigModules = [ "libdv" ];
    platforms = lib.platforms.unix;
  };
})
