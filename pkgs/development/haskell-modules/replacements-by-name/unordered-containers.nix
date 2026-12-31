{
  mkDerivation,
  base,
  bytestring,
  ChasingBottoms,
  containers,
  deepseq,
  hashable,
  hashmap,
  HUnit,
  lib,
  nothunks,
  QuickCheck,
  random,
  tasty,
  tasty-bench,
  tasty-hunit,
  tasty-quickcheck,
  template-haskell,
}:
mkDerivation {
  pname = "unordered-containers";
  version = "0.2.21.1";
  sha256 = "e8ac23020ac14c7f87e8f6f104fe3969c22d4c18e41f5f6270c850b9c03a279a";
  libraryHaskellDepends = [
    base
    deepseq
    hashable
    template-haskell
  ];
  testHaskellDepends = [
    base
    ChasingBottoms
    containers
    hashable
    HUnit
    nothunks
    QuickCheck
    random
    tasty
    tasty-hunit
    tasty-quickcheck
  ];
  benchmarkHaskellDepends = [
    base
    bytestring
    containers
    deepseq
    hashable
    hashmap
    random
    tasty-bench
  ];
  homepage = "https://github.com/haskell-unordered-containers/unordered-containers";
  description = "Efficient hashing-based container types";
  license = lib.licenses.bsd3;
}
