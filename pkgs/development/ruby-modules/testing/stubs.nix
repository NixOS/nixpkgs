{
  stdenv,
  lib,
  ruby,
  callPackage,
  formats,
  ...
}:
let
  mkDerivation =
    { name, ... }@argSet:
    derivation {
      inherit name;
      textPath = (formats.json { }).generate "text.json" (
        lib.filterAttrs (
          n: v:
          builtins.elem n [
            "name"
            "system"
          ]
        ) argSet

      );
      builder = stdenv.shell;
      args = [
        "-c"
        "echo  $(<$textPath) > $out"
      ];
      system = stdenv.hostPlatform.system;
    };
  fetchurl =
    {
      url ? "",
      urls ? [ ],
      ...
    }:
    "fetchurl:${if urls == [ ] then url else builtins.head urls}";

  stdenv' = stdenv // {
    inherit mkDerivation;
    stubbed = true;
  };
  ruby' = ruby // {
    stdenv = stdenv';
    stubbed = true;
  };
in
{
  ruby = ruby';
  buildRubyGem = callPackage ../gem {
    inherit fetchurl;
    ruby = ruby';
  };
  stdenv = stdenv';
}
