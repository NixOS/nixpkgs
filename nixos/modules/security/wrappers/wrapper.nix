{
  lib,
  stdenv,
  unsecvars_header,
  linuxHeaders,
  sourceProg,
  debug ? false,
}:
# For testing:
# $ nix-build -E 'with import <nixpkgs> {}; pkgs.callPackage ./wrapper.nix { sourceProg = "${pkgs.hello}/bin/hello"; debug = true; }'
stdenv.mkDerivation {
  name = "security-wrapper-${baseNameOf sourceProg}";
  buildInputs = [ linuxHeaders ];
  dontUnpack = true;
  CFLAGS = [
    ''-DSOURCE_PROG="${sourceProg}"''
  ]
  ++ (
    if debug then
      [
        "-Werror"
        "-Og"
        "-g"
      ]
    else
      [
        "-Wall"
        "-O2"
      ]
  );
  dontStrip = debug;
  installPhase =
    lib.optionalString (stdenv.hostPlatform.isStatic) ''
      # Until something like https://github.com/NixOS/nixpkgs/pull/515233 is done,
      # hack in static-pie for ASLR. -static is typically appended to in makeStaticBinaries
      # adapter, so override it entirely.
      export NIX_CFLAGS_LINK="-static-pie"
    ''
    + ''
      mkdir -p $out/bin
      $CC $CFLAGS ${./wrapper.c} -I${unsecvars_header} -o $out/bin/security-wrapper
    '';
}
