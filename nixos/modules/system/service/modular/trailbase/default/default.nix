{ pkgs, ... }:
{
  _class = "service";
  imports = [ pkgs.trailbase.services.default ];
}
