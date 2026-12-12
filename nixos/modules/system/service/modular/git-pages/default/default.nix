{ pkgs, ... }:
{
  _class = "service";
  imports = [ pkgs.git-pages.services.default ];
}
