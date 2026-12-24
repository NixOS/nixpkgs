{ callPackage, ... }@args:

callPackage ./generic.nix args {
  version = "1.31.11";
  hash = "sha256-cKlCPArbgsYJLOKu17ckwPtaUMoVdJsb429ddusZkV4=";
  flavor = "mainline";
}
