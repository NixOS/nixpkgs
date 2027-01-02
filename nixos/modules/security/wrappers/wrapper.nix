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
let
  readelf = lib.getExe' stdenv.cc "${stdenv.cc.targetPrefix}readelf";
in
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
    # Until something like https://github.com/NixOS/nixpkgs/pull/515233 is
    # done, hack in static-pie for ASLR. -static is typically appended to in
    # makeStaticBinaries adapter, so override it entirely. `-static-pie` is
    # enabled only for systems we are sure support PIEs. armv7l for sure
    # doesn't support.
    lib.optionalString (with stdenv.hostPlatform; isStatic && (isAarch64 || isx86)) ''
      export NIX_CFLAGS_LINK="-static-pie"
    ''
    + ''
      mkdir -p $out/bin
      $CC $CFLAGS ${./wrapper.c} -I${unsecvars_header} -o $out/bin/security-wrapper
    ''
    # PAM, sudo and friends execve these wrappers by path, so a wrapper with a
    # PT_INTERP that does not exist on NixOS fails with ENOENT and takes all
    # password authentication down with it. That is silent at build time, so
    # check for it rather than shipping a broken setuid binary.
    #
    # This has to live in installPhase and not in installCheckPhase, because
    # stdenv drops the check phases whenever the build platform cannot execute
    # the host platform - which is exactly the cross compilation case that
    # regressed. readelf runs on the build platform, so it works either way.
    + lib.optionalString stdenv.hostPlatform.isStatic ''
      if ${readelf} -l $out/bin/security-wrapper | grep -q INTERP; then
        echo "security-wrapper: expected a static binary, but it is dynamically linked:" >&2
        ${readelf} -hld $out/bin/security-wrapper >&2
        exit 1
      fi
    '';
}
