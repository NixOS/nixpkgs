{
  lib,
  pkgs,
}:

lib.makeScope pkgs.newScope (
  self:
  let
    inherit (self) callPackage;

    bootstrapStdenv = pkgs.stdenv.override (prev: {
      cc = pkgs.mcst.lcc-bootstrap;
      hostPlatform = prev.targetPlatform;
      allowedRequisites = null;
    });

    glibc = callPackage ./glibc {
      stdenv = bootstrapStdenv;
    };
    linuxPackages = callPackage ./linux { };
    lccPackages = callPackage ./lcc { };
  in
  {
    inherit glibc;
    inherit (linuxPackages) linux linux-headers;
    inherit (lccPackages)
      lcc-base
      bintools-unwrapped
      lcc-libs-bin
      bintools-bootstrap
      lcc-bootstrap
      lcc-libs
      lcc-unwrapped
      bintools
      lcc
      ;
  }
)
