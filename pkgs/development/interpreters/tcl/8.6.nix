{
  callPackage,
  fetchurl,
  lib,
  stdenv,
  ...
}@args:

callPackage ./generic.nix (
  args
  // rec {
    release = "8.6";
    version = "${release}.19";

    # Note: when updating, the hash in pkgs/development/libraries/tk/8.6.nix must also be updated!

    src = fetchurl {
      url = "mirror://sourceforge/tcl/tcl${version}-src.tar.gz";
      hash = "sha256-ZnwtMwLJDZ2McoWj3nRO6K2X5yW5WbQEmg9FodemUjg=";
    };

    patches = [
      # Backport of upstream check-in `fd06472ef41e1d73`; see the patch.
      ./8.6-windows-disable-tzdata.patch
    ];

    extraPatch = lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
      substituteInPlace unix/configure unix/configure.in \
        --replace-fail '`uname -s`' '${stdenv.hostPlatform.uname.system}'
    '';
  }
)
