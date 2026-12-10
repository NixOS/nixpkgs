{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  libraw1394,
  argp-standalone,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libavc1394";
  version = "0.5.4";

  src = fetchurl {
    url = "mirror://sourceforge/libavc1394/libavc1394-${finalAttrs.version}.tar.gz";
    hash = "sha256-fLH/CVBq6RHKmGC+9K8IwkA/PhMfbJE6LL1t3KQhW1M=";
  };

  buildInputs = lib.optional stdenv.hostPlatform.isMusl argp-standalone;
  nativeBuildInputs = [ pkg-config ];
  propagatedBuildInputs = [ libraw1394 ];

  strictDeps = true;

  env = lib.optionalAttrs stdenv.hostPlatform.isMusl {
    NIX_LDFLAGS = "-largp";
  };

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "Programming interface for the 1394 Trade Association AV/C (Audio/Video Control) Digital Interface Command Set";
    homepage = "https://sourceforge.net/projects/libavc1394/";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
    pkgConfigModules = [ "libavc1394" ];
  };
})
