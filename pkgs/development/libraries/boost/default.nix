{
  lib,
  callPackage,
  boost-build,
  fetchurl,
}:

let
  makeBoost =
    file:
    lib.fix (
      self:
      callPackage file {
        boost-build = boost-build.override {
          # useBoost allows us passing in src and version from
          # the derivation we are building to get a matching b2 version.
          useBoost = self;
        };
      }
    );
in
{
  boost178 = makeBoost ./1.78.nix;
  boost179 = makeBoost ./1.79.nix;
<<<<<<< HEAD
<<<<<<< HEAD
  boost180 = makeBoost ./1.80.nix;
  boost181 = makeBoost ./1.81.nix;
  boost182 = makeBoost ./1.82.nix;
=======
<<<<<<< HEAD
  boost180 = makeBoost ./1.80.nix;
  boost181 = makeBoost ./1.81.nix;
  boost182 = makeBoost ./1.82.nix;
=======
  boost181 = makeBoost ./1.81.nix;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  boost181 = makeBoost ./1.81.nix;
=======
  boost180 = makeBoost ./1.80.nix;
  boost181 = makeBoost ./1.81.nix;
  boost182 = makeBoost ./1.82.nix;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  boost183 = makeBoost ./1.83.nix;
  boost186 = makeBoost ./1.86.nix;
  boost187 = makeBoost ./1.87.nix;
  boost188 = makeBoost ./1.88.nix;
<<<<<<< HEAD
<<<<<<< HEAD
  boost189 = makeBoost ./1.89.nix;
=======
<<<<<<< HEAD
  boost189 = makeBoost ./1.89.nix;
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  boost189 = makeBoost ./1.89.nix;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  boost190 = makeBoost ./1.90.nix;
  boost191 = makeBoost ./1.91.nix;
  boost192 = makeBoost ./1.92.nix;
  boost193 = makeBoost ./1.93.nix;
}
