{ callPackage, ... }@args:

callPackage ./generic.nix (
  {
    version = "37.0";
    hash = "sha256-2n1Iz7TkbwMCZZBRxKCIfv5HPEaZffS4KV25E9oS4R8=";
  }
  // args
)
