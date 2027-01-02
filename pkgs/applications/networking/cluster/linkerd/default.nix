{ callPackage }:

(callPackage ./generic.nix { }) {
  channel = "stable";
  version = "2.20";
  sha256 = "0mz24d3bhc3li9qwxh0zx00c1vqr0bdd879fhn67ddfzmf09gkws";
  vendorHash = "sha256-wTllIS5V88+oc88hykSY2t2/MLrwtN9lDtrQxPT3e8E=";
}
