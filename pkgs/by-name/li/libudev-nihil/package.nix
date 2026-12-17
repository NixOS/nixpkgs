{
  lib,
  stdenvNoCC,
  zig_0_17,
  hwdata,
  fetchFromTangled,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  __structuredAttrs = true;
  pname = "libudev-nihil";
  version = "0.2.0";

  src = fetchFromTangled {
    did = "did:plc:zs5aqbtp2n5ei2pbdqrq5ot6";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ILpR0qSBI/GQAzFbrsPBjxgYu3bEkUTuD7+w4j/bjTY=";
  };

  strictDeps = true;

  nativeBuildInputs = [ zig_0_17.hook ];

  zigBuildFlags = [
    "-Dusb-ids-path=${hwdata}/share/hwdata/usb.ids"
  ];

  meta = {
    description = "Feature rich, daemonless replacement for libudev";
    homepage = "https://tangled.org/r0chd.pl/libudev-nihil";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.r0chd ];
    pkgConfigModules = [ "libudev" ];
    platforms = lib.platforms.linux;
  };
})
