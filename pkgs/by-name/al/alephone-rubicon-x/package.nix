{ alephone, fetchurl }:

alephone.makeWrapper {
  pname = "rubicon-x";
  version = "20240421";
  desktopName = "Marathon-Rubicon-X";

  zip = fetchurl {
    url = "http://files5.bungie.org/marathon/marathonRubiconX.zip";
    hash = "sha256-THghz0kLAjayCTXaHRouV9NKvugY8LvwHndxmjrHPXA=";
  };

  sourceRoot = "Rubicon X";

  meta = {
    description = "Unofficial forth chapter of the Marathon series";
    longDescription = ''
      Rubicon X is a free, cross platform, first person shooter that continues the story of Bungie’s Marathon trilogy. First released as Marathon:Rubicon in 2001, Rubicon X is a complete overhaul of the original. It features all new high-resolution artwork, new and updated maps, and enough surprises to feel like a whole new game.
    '';
    homepage = "http://www.marathonrubicon.com/";
  };

}
