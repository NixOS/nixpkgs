# Test:
#   ../../../modules/generic/meta-maintainers/test.nix
{ lib, ... }:
let
  inherit (lib)
    mkOption
    types
    ;

  # The resulting value of this type shows where all values were defined
  sourceList = types.listOf types.raw // {
    merge =
      loc: defs: builtins.listToAttrs (builtins.map ({ file, value }: { name = file; inherit value; }) defs);
  };
in
{
  _class = null; # not specific to NixOS
  options = {
    meta = {
      maintainers = mkOption {
        type =
          let
            allMaintainers = lib.attrValues lib.maintainers;
          in
          lib.types.addCheck sourceList (lib.all (v: lib.elem v allMaintainers))
          // {
            description = "list of lib.maintainers";
          };
        default = [ ];
        example = lib.literalExpression "[ lib.maintainers.alice lib.maintainers.bob ]";
        description = ''
          List of maintainers of each module.
          This option should be defined at most once per module.

          The option value is not a list of maintainers, but an attribute set that maps module file names to lists of maintainers.
        '';
      };
      teams = mkOption {
        type =
          let
            allTeams = lib.attrValues lib.teams;
          in
          lib.types.addCheck sourceList (lib.all (v: lib.elem v allTeams))
          // {
            description = "list of lib.teams";
          };
        default = [ ];
        example = lib.literalExpression "[ lib.teams.acme lib.teams.haskell ]";
        description = ''
          List of team maintainers of each module.
          This option should be defined at most once per module.
        '';
      };
    };
  };
  meta.maintainers = with lib.maintainers; [
    pierron
    roberth
  ];
}
