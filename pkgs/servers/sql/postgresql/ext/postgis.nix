{
  autoconf,
  automake,
  cunit,
  docbook5,
  fetchFromGitHub,
  gdalMinimal,
  geos,
  gmp,
  jitSupport,
  json_c,
  lib,
  libiconv,
  libtool,
  libxml2,
  libxslt,
  llvm,
  pcre2,
  perl,
  pkg-config,
  postgresql,
  postgresqlBuildExtension,
  postgresqlTestExtension,
  postgresqlTestHook,
  proj,
  protobufc,
  stdenv,
  which,

  withSfcgal ? false,
  sfcgal,
}:

let
  gdal = gdalMinimal;
in
postgresqlBuildExtension (finalAttrs: {
  pname = "postgis";
  # Keep the starting version in passthru.tests.upgrade pinned to 3.6.4.
  # It tests migration from bundled extensions to the current standalone packages.
  # Revisit the test when we drop support for upgrades from PostGIS 3.6.
  version = "3.7.0";

  outputs = [
    "out"
    "doc"
  ];

  src = fetchFromGitHub {
    owner = "postgis";
    repo = "postgis";
    tag = finalAttrs.version;
    hash = "sha256-38bL4TdzciqOtwCH3Lbxuz9ZTb6qEmLBrDXujgJ/A5s=";
  };

  buildInputs = [
    geos
    gmp
    proj
    gdal
    json_c
    protobufc
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin libiconv
  ++ lib.optional withSfcgal sfcgal;

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    libxml2
    perl
    pkg-config
    protobufc
    which
  ]
  ++ lib.optional jitSupport llvm;

  dontDisableStatic = true;

  checkInputs = [
    cunit
  ];

  nativeCheckInputs = [
    postgresql
    postgresqlTestHook
    libxslt
  ];

  postgresqlTestUserOptions = "LOGIN SUPERUSER";

  # postgis config directory assumes /include /lib from the same root for json-c library
  env.NIX_LDFLAGS = "-L${lib.getLib json_c}/lib";

  setOutputFlags = false;
  preConfigure = ''
    ./autogen.sh
  '';

  configureFlags =
    let
      isCross = stdenv.hostPlatform.config != stdenv.buildPlatform.config;
    in
    [
      (lib.withFeatureAs true "pgconfig" "${postgresql.pg_config}/bin/pg_config")
      (lib.withFeatureAs true "gdalconfig" "${gdal}/bin/gdal-config")
      (lib.withFeatureAs true "jsondir" (lib.getDev json_c))
      (lib.withFeatureAs true "xml2config" (lib.getExe' (lib.getDev libxml2) "xml2-config"))
      (lib.withFeatureAs withSfcgal "sfcgal" "${sfcgal}/bin/sfcgal-config")
      (lib.withFeature (!isCross) "json") # configure: error: cannot check for file existence when cross compiling
    ];

  makeFlags = [
    "PERL=${perl}/bin/perl"
  ];

  doCheck = stdenv.hostPlatform.isLinux;

  preCheck = ''
    substituteInPlace doc/postgis-out.xml --replace-fail "http://docbook.org/xml/5.0/dtd/docbook.dtd" "${docbook5}/xml/dtd/docbook/docbookx.dtd"
    # The test suite hardcodes it to use /tmp.
    export PGIS_REG_TMPDIR="$TMPDIR/pgis_reg"
  '';

  # create aliases for all commands adding version information
  postInstall = ''
    for prog in $out/bin/*; do # */
      ln -s $prog $prog-${finalAttrs.version}
    done

    mkdir -p $doc/share/doc/postgis
    mv doc/* $doc/share/doc/postgis/
  '';

  passthru.tests.extension = postgresqlTestExtension {
    inherit (finalAttrs) finalPackage;
    sql = ''
      CREATE EXTENSION postgis;
      CREATE EXTENSION postgis_raster;
      CREATE EXTENSION postgis_topology;
      -- st_makepoint goes through c code
      select st_makepoint(1, 1);
    ''
    + lib.optionalString withSfcgal ''
      CREATE EXTENSION postgis_sfcgal;
      CREATE TABLE geometries (
        name varchar,
        geom geometry(PolygonZ) NOT NULL
      );

      INSERT INTO geometries(name, geom) VALUES
        ('planar geom', 'PolygonZ((1 1 0, 1 2 0, 2 2 0, 2 1 0, 1 1 0))'),
        ('nonplanar geom', 'PolygonZ((1 1 1, 1 2 -1, 2 2 2, 2 1 0, 1 1 1))');

      SELECT name from geometries where cg_isplanar(geom);
    '';
    asserts = [
      {
        query = "postgis_version()";
        expected = "'${lib.versions.major finalAttrs.version}.${lib.versions.minor finalAttrs.version} USE_GEOS=1 USE_PROJ=1 USE_STATS=1'";
        description = "postgis_version() returns correct values.";
      }
    ]
    ++ lib.optional withSfcgal {
      query = "postgis_sfcgal_version()";
      expected = "'${sfcgal.version}'";
      description = "postgis_sfcgal_version() returns correct value.";
    };
  };

  passthru.tests.upgrade =
    let
      # Start with the actual bundled extensions, including their old library paths.
      bundled = finalAttrs.finalPackage.overrideAttrs (
        final: prev: {
          version = "3.6.4";
          src = fetchFromGitHub {
            owner = "postgis";
            repo = "postgis";
            tag = final.version;
            hash = "sha256-ZRBrZ23s0w3noFU6L3Ke9G/Z8d7xGGg3qo/2GPDpbK4=";
          };
          buildInputs = lib.remove gmp prev.buildInputs ++ [ pcre2.dev ];
        }
      );
      oldServer = postgresql.withPackages (_: [ bundled ]);
      withTiger = lib.versionAtLeast postgresql.version "16";
    in
    postgresqlTestExtension {
      inherit (finalAttrs) finalPackage;
      name = "postgis-test-upgrade";
      withPackages = [ "address_standardizer" ] ++ lib.optional withTiger "postgis_tiger_geocoder";
      postgresqlStartCommands = "${oldServer}/bin/pg_ctl start";
      # Use a made-up abbreviation (NIXRD) so the assertion after the upgrade
      # checks that a custom entry survived without relying on upstream data.
      postgresqlTestSetupPost = ''
        psql -v ON_ERROR_STOP=1 <<'SQL'
          CREATE EXTENSION postgis VERSION '${bundled.version}';
          CREATE EXTENSION address_standardizer VERSION '${bundled.version}';
          CREATE EXTENSION address_standardizer_data_us VERSION '${bundled.version}';
          ${lib.optionalString withTiger "CREATE EXTENSION postgis_tiger_geocoder VERSION '${bundled.version}' CASCADE;"}
          INSERT INTO us_lex (seq, word, stdword, token, is_custom) VALUES (1, 'NIXRD', 'ROAD', 2, true);
        SQL
        pg_ctl stop
        pg_ctl start
      '';
      sql = ''
        ALTER EXTENSION postgis UPDATE;
        ALTER EXTENSION address_standardizer UPDATE;
        ALTER EXTENSION address_standardizer_data_us UPDATE;
        DO $$ BEGIN
          ASSERT (standardize_address(
            'us_lex', 'us_gaz', 'us_rules', '1 Devonshire Nixrd, Boston, MA 02109'
          )).suftype = 'ROAD';
        END $$;
      ''
      + lib.optionalString withTiger ''
        ALTER EXTENSION postgis_tiger_geocoder UPDATE;
        SET search_path = public, tiger;
        DO $$ BEGIN
          ASSERT (normalize_address('1 Devonshire Place, Boston, MA 02109')).zip = '02109';
        END $$;
      '';
      asserts = [
        {
          query = "SELECT count(*) FROM pg_available_extensions WHERE installed_version <> default_version";
          expected = "0";
          description = "All installed extensions are up to date";
        }
      ];
    };

  meta = {
    description = "Geographic Objects for PostgreSQL";
    homepage = "https://postgis.net/";
    changelog = "https://git.osgeo.org/postgis/postgis/raw/tag/${finalAttrs.version}/NEWS";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    teams = [ lib.teams.geospatial ];
    inherit (postgresql.meta) platforms;
  };
})
