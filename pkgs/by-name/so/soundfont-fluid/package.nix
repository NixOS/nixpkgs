{
  lib,
  fetchurl,
  stdenvNoCC,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "soundfont-fluid";
  version = "3.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "mirror://debian/pool/main/f/fluid-soundfont/fluid-soundfont_${finalAttrs.version}.orig.tar.gz";
    hash = "sha256-JiGsqhx45KvbJL3RYyMMxXfmEnaTbWqm4xgFghQvA0M=";
  };

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/soundfonts FluidR3_GM.sf2 FluidR3_GS.sf2
    ln -s FluidR3_GM.sf2 $out/share/soundfonts/FluidR3_GM2-2.sf2
    install -Dm444 -t $out/share/doc/soundfont-fluid README
    install -Dm444 -t $out/share/licenses/soundfont-fluid COPYING

    runHook postInstall
  '';

  meta = {
    description = "Frank Wen's pro-quality GM/GS soundfont";
    homepage = "https://www.ibiblio.org/thammer/HammerSound/hs_frontpage.html";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.all;
  };
})
