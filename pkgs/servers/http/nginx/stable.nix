{ callPackage, ... }@args:

callPackage ./generic.nix args {
  version = "1.30.9";
  hash = "sha256-rJ0r3ubaH5jhLu3yV3UEjassoiU6SXn1TwQC6q9BQDk=";
  flavor = "stable";
}
