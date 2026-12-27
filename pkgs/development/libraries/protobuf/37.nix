{ callPackage, ... }@args:

callPackage ./generic.nix (
  {
    version = "37.1";
    hash = "sha256-pC8ypr1RyfRjRoFs5zf/uTl+Y8iJLoHlv3niYAnkCQw=";
  }
  // args
)
