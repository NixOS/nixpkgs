{
  fetchurl,
  lib,
  perl,
  postgresql,
  postgresqlBuildExtension,
  postgresqlTestExtension,
}:

postgresqlBuildExtension (finalAttrs: {
  pname = "postgis_tiger_geocoder";
  version = "2025.2";

  src = fetchurl {
    url = "https://download.osgeo.org/postgis/source/postgis_tiger_geocoder/postgis_tiger_geocoder-${finalAttrs.version}.tar.gz";
    hash = "sha256-wzz7+0B4Xbh1Sja+ZgYOjQI3c+fhvo+4piK7PEjbn1Q=";
  };

  nativeBuildInputs = [ perl ];

  passthru.tests.extension = postgresqlTestExtension {
    inherit (finalAttrs) finalPackage;
    withPackages = [ "postgis" ];
    sql = ''
      CREATE EXTENSION postgis_tiger_geocoder CASCADE;
      SET search_path = public, tiger;
    '';
    asserts = [
      {
        query = "(normalize_address('1 Devonshire Place, Boston, MA 02109')).zip";
        expected = "'02109'";
        description = "Normalize an address without loading census data";
      }
    ];
  };

  meta = {
    description = "Geocoder and reverse geocoder for PostGIS using US Census TIGER data";
    homepage = "https://gitea.osgeo.org/postgis/postgis_tiger_geocoder";
    changelog = "https://gitea.osgeo.org/postgis/postgis_tiger_geocoder/src/tag/${finalAttrs.version}/NEWS.md";
    license = lib.licenses.gpl2Only;
    maintainers = [ lib.maintainers.joshainglis ];
    inherit (postgresql.meta) platforms;
    broken = lib.versionOlder postgresql.version "16";
  };
})
