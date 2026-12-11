{
  mkDerivation,
  attoparsec,
  base,
  fetchFromTangled,
  filepath,
  hercules-ci-optparse-applicative,
  hpack,
  lib,
  nix-derivation,
  process,
  relude,
  unix,
}:
mkDerivation rec {
  pname = "nix-run";
  version = "0.1.0.0-alpha.2";
  src = fetchFromTangled {
    did = "did:plc:jhj73bgwgby7m5sudz5jk6gb";
    tag = version;
    hash = "sha256-vnYD3N32H6eEPLis8eNlglXVY+guP5DDKCf2z7CLzwA=";
  };

  # Package requires base >=4.20.2.0 && <4.21, which rejects base 4.21 from GHC 9.12
  jailbreak = true;

  isLibrary = false;
  isExecutable = true;
  libraryToolDepends = [ hpack ];
  executableHaskellDepends = [
    attoparsec
    base
    filepath
    hercules-ci-optparse-applicative
    nix-derivation
    process
    relude
    unix
  ];
  prePatch = "hpack";
  homepage = "https://tangled.org/weethet.eurosky.social/nix-run";
  license = lib.licenses.bsd3;
  mainProgram = "nix-run";
}
