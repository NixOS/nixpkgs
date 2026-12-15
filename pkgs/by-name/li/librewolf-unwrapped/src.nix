{
  lib,
  fetchurl,
  fetchFromForgejo,
}:
let
  src = lib.importJSON ./src.json;
in
{
  inherit (src) packageVersion;
  source = fetchFromForgejo (
    src.source
    // {
      domain = "librewolf.dev";
      owner = "librewolf";
      repo = "source";
      forceFetchGit = true;
    }
  );
  firefox = fetchurl (
    src.firefox
    // {
      url = "mirror://mozilla/firefox/releases/${src.firefox.version}/source/firefox-${src.firefox.version}.source.tar.xz";
    }
  );

  firefoxVersion = src.firefox.version;
}
