{
  callPackage,
  fetchurl,
  tcl,
  ...
}@args:

callPackage ./generic.nix (
  args
  // {

    src = fetchurl {
      url = "mirror://sourceforge/tcl/tk${tcl.version}-src.tar.gz";
      hash = "sha256-gZ5LYP8P83WVZz1phIqQN3UDNmcooxDsnHrw70630BM=";
    };

    patches = [
      ./tk-8_6_13-find-library.patch
    ];

  }
)
