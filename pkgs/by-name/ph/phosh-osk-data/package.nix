let
  sources = builtins.fromJSON (builtins.readFile ./sources.json);
in
{
  lib,
  stdenvNoCC,
  fetchurl,
  languages ? lib.mapAttrsToList (lang: _: lang) sources.languages,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit (sources) version;
  pname = "phosh-osk-data";

  srcs = map (
    lang:
    fetchurl {
      url = "https://data.phosh.mobi/osk-data/${finalAttrs.version}/presage/database_${lang}.db";
      hash = sources.languages.${lang};
    }
  ) languages;

  dontUnpack = true;

  strictDeps = true;

  installPhase = ''
    runHook preInstall
  ''
  + lib.concatMapStringsSep "\n" (data: ''
    install -Dm644 ${data} "$out/share/phosh/osk/presage/${data.name}"
  '') finalAttrs.srcs
  + ''
    runHook postInstall
  '';

  passthru = {
    updateScript = ./update.sh;
  };

  __structuredAttrs = true;

  meta = {
    description = "OSK completion data for Phosh";
    homepage = "https://gitlab.gnome.org/World/Phosh/phosh-osk-data";
    changelog = "https://gitlab.gnome.org/World/Phosh/phosh-osk-data/-/blob/v${finalAttrs.version}/NEWS";
    maintainers = with lib.maintainers; [ ungeskriptet ];
    license = with lib.licenses; [ cc-by-sa-40 ];
  };
})
