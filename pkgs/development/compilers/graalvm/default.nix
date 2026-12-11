{
  lib,
  pkgs,
  config,
}:

lib.makeScope pkgs.newScope (
  self:
  {
    buildGraalvm = self.callPackage ./community-edition/buildGraalvm.nix;

    buildGraalvmProduct = self.callPackage ./community-edition/buildGraalvmProduct.nix;

    graalvm-ce = self.callPackage ./community-edition/graalvm-ce { };

<<<<<<< HEAD
<<<<<<< HEAD
    graalvm-ce-musl = self.callPackage ./community-edition/graalvm-ce { useMusl = true; };
=======
<<<<<<< HEAD
<<<<<<< HEAD
    graalvm-ce-musl = self.callPackage ./community-edition/graalvm-ce { useMusl = true; };
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    graalvm-ce-musl =
      (self.callPackage ./community-edition/graalvm-ce { useMusl = true; }).overrideAttrs
        (old: {
          meta = old.meta // {
            # due to musl usage building outside of x86_64 is broken
            platforms = [ "x86_64-linux" ];
          };
        });
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    graalvm-ce-musl = self.callPackage ./community-edition/graalvm-ce { useMusl = true; };
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    graaljs = self.callPackage ./community-edition/graaljs { };

    graalnodejs = self.callPackage ./community-edition/graalnodejs { };

    graalpy = self.callPackage ./community-edition/graalpy { };

    truffleruby = self.callPackage ./community-edition/truffleruby { };

<<<<<<< HEAD
<<<<<<< HEAD
    graalvm-oracle_25 = (self.callPackage ./graalvm-oracle { version = "25"; }).overrideAttrs (prev: {
      autoPatchelfIgnoreMissingDeps = [ "libonnxruntime.so.1" ];
    });
=======
<<<<<<< HEAD
    graalvm-oracle_25 = (self.callPackage ./graalvm-oracle { version = "25"; }).overrideAttrs (prev: {
      autoPatchelfIgnoreMissingDeps = [ "libonnxruntime.so.1" ];
    });
=======
    graalvm-oracle_25 = (self.callPackage ./graalvm-oracle { version = "25"; }).overrideAttrs {
      autoPatchelfIgnoreMissingDeps = [ "libonnxruntime.so.1" ];
    };
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    graalvm-oracle_25 = (self.callPackage ./graalvm-oracle { version = "25"; }).overrideAttrs {
      autoPatchelfIgnoreMissingDeps = [ "libonnxruntime.so.1" ];
    };
=======
    graalvm-oracle_25 = (self.callPackage ./graalvm-oracle { version = "25"; }).overrideAttrs (prev: {
      autoPatchelfIgnoreMissingDeps = [ "libonnxruntime.so.1" ];
    });
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    graalvm-oracle_17 = self.callPackage ./graalvm-oracle { version = "17"; };
    graalvm-oracle = self.graalvm-oracle_25;
  }
  // lib.optionalAttrs config.allowAliases {
    graalvm-oracle_22 = throw "GraalVM 22 is EOL, use a newer version instead";
    graalvm-oracle_23 = throw "GraalVM 23 is EOL, use a newer version instead";
    graalvm-oracle_24 = throw "GraalVM 24 is EOL, use a newer version instead";
    graalvm-oracle_25-ea = throw "GraalVM 25-ea has been replaced by GraalVM 25";
  }
)
