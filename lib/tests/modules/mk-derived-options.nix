{
  lib,
  config,
  options,
  ...
}:
let
  inherit (lib.options) mkIntOption mkStrListOption mkStrOption;
in
{
  options = {
    intOpt = mkIntOption "an int" 42 { };
    strOpt = mkStrOption "a str" "hello" { };
    strListOpt = mkStrListOption "a str list" [ "a" "b" ] { };

    strOptWithExample = mkStrOption "a str with example" "foo" {
      example = "bar";
    };

    strListOptResult = lib.mkOption {
      default = lib.concatStringsSep "," config.strListOpt;
    };
  };
}
