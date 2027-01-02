{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fping";
  version = "5.6";

  src = fetchurl {
    url = "https://www.fping.org/dist/fping-${finalAttrs.version}.tar.gz";
    hash = "sha256-+1oV4a1c6PKHOD2YW6GIGMg9JGDHpd9PZbI2IwADXZM=";
  };

  configureFlags = [
    "--enable-ipv6"
    "--enable-ipv4"
  ];

  outputs = [
    "out"
    "man"
  ];

  meta = {
    description = "Send ICMP echo probes to network hosts";
    homepage = "http://fping.org/";
    changelog = "https://github.com/schweikert/fping/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd0;
    mainProgram = "fping";
    maintainers = with lib.maintainers; [ fab ];
    platforms = lib.platforms.all;
  };
})
