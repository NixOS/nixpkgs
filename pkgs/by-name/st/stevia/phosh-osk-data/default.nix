{
  lib,
  symlinkJoin,
  runCommand,
  fetchurl,
  presage,
}:
let
  sources = builtins.fromJSON (builtins.readFile ./sources.json);
in
builtins.mapAttrs (
  lang: hash:
  let
    sqliteDb = fetchurl {
      url = "https://data.phosh.mobi/osk-data/${sources.version}/presage/database_${lang}.db";
      inherit hash;
    };
  in
  runCommand "phosh-osk-data-${lang}"
    {
      inherit (sources) version;

      strictDeps = true;
      __structuredAttrs = true;

      nativeBuildInputs = [ presage ];

      passthru = {
        updateScript = ./update.sh;
      };

      meta = {
        description = "OSK completion data for Phosh (${lang})";
        homepage = "https://gitlab.gnome.org/World/Phosh/phosh-osk-data";
        changelog = "https://gitlab.gnome.org/World/Phosh/phosh-osk-data/-/blob/v${sources.version}/NEWS";
        maintainers = with lib.maintainers; [ ungeskriptet ];
        license = with lib.licenses; [ cc-by-sa-40 ];
      };
    }
    ''
      sqlite2marisa ${sqliteDb} "$out"/share/phosh/osk/presage/database_${lang}
    ''
) sources.languages
