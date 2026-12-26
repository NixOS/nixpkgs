{
  pkgs,
  lib,
  qtcreator,
  ...
}:
f:
let
  plugins_arg = lib.concatMapStringsSep " " (
    val: "-pluginpath ${val.outPath}/lib/qtcreator/plugins/"
  ) f;
  qtcreator_runner = pkgs.writeShellScriptBin "qtcreator" ''
    exec ${lib.getExe qtcreator} ${plugins_arg} "$@"
  '';
in
pkgs.symlinkJoin {
  inherit (qtcreator) version meta;
  name = "qtcreator-with-plugins";
  paths = [
    qtcreator_runner
    qtcreator
  ];
}
