{
  callPackage,
  fetchzip,
  lib,
  stdenv,
  ...
}@args:

callPackage ./generic.nix (
  args
  // rec {
    release = "9.0";
    version = "${release}.5";

    # Note: when updating, the hash in pkgs/development/libraries/tk/9.0.nix must also be updated!

    src = fetchzip {
      url = "mirror://sourceforge/tcl/tcl${version}-src.tar.gz";
      hash = "sha256-XHjz/1EoCPrzTG3HmI8a+JG5PFtC7O7sdlZrRlqer1A=";
    };

    extraPatch = lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
      substituteInPlace unix/configure unix/configure.ac \
        --replace-fail '`uname -s`' '${stdenv.hostPlatform.uname.system}'
    '';
  }
)
