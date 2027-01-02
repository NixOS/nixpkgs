{
  lib,
  stdenv,
  fetchurl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libraw1394";
  version = "2.1.2";

  src = fetchurl {
    url = "mirror://kernel/linux/libs/ieee1394/libraw1394-${finalAttrs.version}.tar.gz";
    hash = "sha256-3cTjJyHN/mgNlkqu3misYGogzRfdK6cOLX4GkghqtXw=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Library providing direct access to the IEEE 1394 bus through the Linux 1394 subsystem's raw1394 user space interface";
    homepage = "https://ieee1394.wiki.kernel.org/index.php/Libraries#libraw1394";
    license = lib.licenses.lgpl21Plus;
    pkgConfigModules = [ "libraw1394" ];
    platforms = lib.platforms.linux;
  };
})
