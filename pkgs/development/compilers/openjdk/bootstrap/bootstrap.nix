{
  callPackage,
  lib,
  linkFarm,
  newScope,
  openjdk8,
}:
let
  fetchGuixPatch = callPackage ./guix-patch.nix { };

  baseScope = lib.makeScope newScope (self: {
    inherit fetchGuixPatch;

    jikes = self.callPackage ./1-base/jikes.nix { };
    classpath-bootstrap = self.callPackage ./1-base/classpath-bootstrap.nix { };
    jamvm-1-bootstrap = self.callPackage ./1-base/jamvm-1-bootstrap.nix { };
    ant-bootstrap = self.callPackage ./1-base/ant-bootstrap.nix { };
    ecj-bootstrap = self.callPackage ./1-base/ecj-bootstrap.nix { };
    ecj-javac-wrapper = self.callPackage ./1-base/ecj-javac-wrapper.nix { };
  });

  preJdkScope = lib.makeScope newScope (self: {
    inherit fetchGuixPatch;
    inherit (baseScope)
      ant-bootstrap
      classpath-bootstrap
      ecj-bootstrap
      ecj-javac-wrapper
      jamvm-1-bootstrap
      ;

    classpath = self.callPackage ./2-prejdk/classpath.nix { };
    classpath-devel = self.callPackage ./2-prejdk/classpath-devel.nix { };
    jamvm = self.callPackage ./2-prejdk/jamvm.nix { };
    ecj-javac-wrapper-final = self.ecj-javac-wrapper.override {
      jamvm-1-bootstrap = self.jamvm;
      classpath-bootstrap = self.classpath-devel;
    };
    ecj4-bootstrap = self.callPackage ./2-prejdk/ecj4-bootstrap.nix { };
    ecj4-javac-wrapper = self.ecj-javac-wrapper-final.override {
      ecj-bootstrap = self.ecj4-bootstrap;
    };
    jamvm-with-ecj4 = self.jamvm.override {
      ecj-javac-wrapper = self.ecj4-javac-wrapper;
    };
  });

  jdkScope = lib.makeScope newScope (self: {
    inherit fetchGuixPatch;
    inherit (baseScope) ant-bootstrap;
    inherit (preJdkScope) classpath-devel ecj4-javac-wrapper jamvm-with-ecj4;

    icedtea = self.callPackage ./3-jdk/icedtea-7.nix { };
    # jdk8u accepts a JDK 7 boot JDK, so nixpkgs' own openjdk8 can replace IcedTea 8
    openjdk8 = openjdk8.override { jdk-bootstrap = self.icedtea; };
  });
in
{
  inherit (baseScope) jikes;
  inherit (preJdkScope) classpath;
  inherit (jdkScope) openjdk8 icedtea;

  all = linkFarm "openjdk-bootstrap-all" (
    lib.filterAttrs (_: lib.isDerivation) (baseScope // preJdkScope // jdkScope)
  );
}
