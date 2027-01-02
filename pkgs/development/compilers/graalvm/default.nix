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

    graalvm-ce-musl =
      (self.callPackage ./community-edition/graalvm-ce { useMusl = true; }).overrideAttrs
        (old: {
          meta = old.meta // {
            # due to musl usage building outside of x86_64 is broken
            platforms = [ "x86_64-linux" ];
          };
        });

    graaljs = self.callPackage ./community-edition/graaljs { };

    graalnodejs = self.callPackage ./community-edition/graalnodejs { };

    graalpy = self.callPackage ./community-edition/graalpy { };

    truffleruby = self.callPackage ./community-edition/truffleruby { };

    graalvm-oracle_25 = (self.callPackage ./graalvm-oracle { version = "25"; }).overrideAttrs {
      autoPatchelfIgnoreMissingDeps = [ "libonnxruntime.so.1" ];
    };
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
