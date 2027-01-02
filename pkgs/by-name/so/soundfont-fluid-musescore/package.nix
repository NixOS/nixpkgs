{
  lib,
  fetchurl,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation {
  pname = "soundfont-fluid-musescore";
  version = "2.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://ftp.osuosl.org/pub/musescore/soundfont/fluid-soundfont.tar.gz";
    hash = "sha256-yBV2nkTYbxUHuUamxIyZfH9lBpmuoexLEbpm40FcJrk=";
  };

  installPhase = ''
    runHook preInstall

    install -Dm444 "FluidR3 GM2-2.SF2" $out/share/soundfonts/FluidR3_GM2-2.sf2
    ln -s FluidR3_GM2-2.sf2 $out/share/soundfonts/FluidR3_GM.sf2
    install -Dm444 -t $out/share/doc/soundfont-fluid-musescore Changelog.txt

    runHook postInstall
  '';

  sourceRoot = ".";

  meta = {
    description = "FluidR3 GM soundfont with MuseScore's extended violin range";
    homepage = "https://musescore.org/en/node/8027";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.all;
  };
}
