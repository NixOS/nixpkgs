{
  fetchFromGitHub,
  lib,
  pcre2,
  postgresql,
  postgresqlBuildExtension,
  postgresqlTestExtension,
}:

postgresqlBuildExtension (finalAttrs: {
  pname = "address_standardizer";
  version = "3.7.0";

  src = fetchFromGitHub {
    owner = "postgis";
    repo = "address_standardizer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-13kI9VmSCYDUy5fv3v/lA9K8uPf0aWOo4xAGCjJq648=";
  };

  buildInputs = [ pcre2 ];

  # PostgreSQL treats ANY as a literal version. Expose both upstream upgrade
  # scripts under the versions bundled with PostGIS 3.6.
  postInstall = ''
    for script in "$out"/share/postgresql/extension/*--ANY--*.sql; do
      for version in 3.6.{0..4}; do
        ln -sr "$script" "''${script/--ANY--/--$version--}"
      done
    done
  '';

  passthru.tests.extension = postgresqlTestExtension {
    inherit (finalAttrs) finalPackage;
    sql = ''
      CREATE EXTENSION address_standardizer;
      CREATE EXTENSION address_standardizer_data_us;
    '';
    asserts = [
      {
        query = "(standardize_address('us_lex', 'us_gaz', 'us_rules', '1 Devonshire Place, Boston, MA 02109')).house_num";
        expected = "'1'";
        description = "Standardize a US address using the supplied data";
      }
    ];
  };

  meta = {
    description = "PostgreSQL extensions for parsing and standardizing addresses with US reference data";
    homepage = "https://github.com/postgis/address_standardizer";
    changelog = "https://github.com/postgis/address_standardizer/blob/v${finalAttrs.version}/NEWS.md";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.joshainglis ];
    inherit (postgresql.meta) platforms;
  };
})
