{
  lib,
  mkDerivation,
  makeMinimal,
  bsdSetupHook,
  openbsdSetupHook,
  install,
  rpcgen,
  mtree,
  pax,
  perl,
  buildPackages,
}:
mkDerivation {
  path = "include";
  noCC = true;

  extraPaths = [
    "lib"
    #"sys"
    "sys/arch"
    # LDIRS from the mmakefile
    "sys/crypto"
    "sys/ddb"
    "sys/dev"
    "sys/isofs"
    "sys/miscfs"
    "sys/msdosfs"
    "sys/net"
    "sys/netinet"
    "sys/netinet6"
    "sys/netmpls"
    "sys/net80211"
    "sys/nfs"
    "sys/ntfs"
    "sys/scsi"
    "sys/sys"
    "sys/ufs"
    "sys/uvm"
  ];

  nativeBuildInputs = [
    bsdSetupHook
    install
    makeMinimal
    mtree
    openbsdSetupHook
    pax
    perl
    rpcgen
  ];

  postPatch = ''
    substituteInPlace lib/libcrypto/Makefile --replace-fail /usr/bin/perl perl
  '';

  makeFlags = [
    "RPCGEN_CPP=${buildPackages.stdenv.cc.cc}/bin/cpp"
    "-B"
  ];

  headersOnly = true;

  # The includes loop ignores errors from individual libraries.
  postIncludes = ''
    test -s "$out/include/openssl/obj_mac.h"
  '';

  meta = {
    description = "OpenBSD system headers";
    license =
      with lib.licenses;
      AND [
        bsd1
        bsd2
        bsd3
        bsdOriginal
        cmuMach
        free # Additional notices in device and crypto headers
        genericXts
        hpndSellVariant
        isc
        mit
        openssl # LibreSSL headers
        publicDomain
        sunPro # math.h
        x11DistributeModificationsVariant # curses.h
        zlib
      ];
  };
}
