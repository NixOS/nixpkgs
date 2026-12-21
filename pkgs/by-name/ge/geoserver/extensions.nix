# DO *NOT* MODIFY THE LINES CONTAINING "hash = ..." OR "version = ...".
# THEY ARE GENERATED. SEE ./update.sh.
{
  fetchzip,
  libjpeg,
  netcdf,
  pkgs,
  stdenv,
}:

let
  mkGeoserverExtension =
    {
      name,
      version,
      hash,
      buildInputs ? [ ],
    }:
    stdenv.mkDerivation {
      pname = "geoserver-${name}-extension";
      inherit buildInputs version;

      src = fetchzip {
        url = "https://sourceforge.net/projects/geoserver/files/GeoServer/${version}/extensions/geoserver-${version}-${name}-plugin.zip";
        inherit hash;
        # We expect several files.
        stripRoot = false;
      };

      installPhase = ''
        runHook preInstall

        DIR=$out/share/geoserver/webapps/geoserver/WEB-INF/lib
        mkdir -p $DIR
        cp -r $src/* $DIR

        runHook postInstall
      '';
    };
in

{
  app-schema = mkGeoserverExtension {
    name = "app-schema";
    version = "3.0.3"; # app-schema
    hash = "sha256-k8+vT/hFuCNmUwwZbRSF9i6AXy0fF/R9FRxG+rbm3nU="; # app-schema
  };

  arcgrid = mkGeoserverExtension {
    name = "arcgrid";
    version = "3.0.3"; # arcgrid
    hash = "sha256-+UeHh3A1SrdOHtd/L7caoyNHkyy22Ej7CR2pYx0kJPQ="; # arcgrid
  };

  authkey = mkGeoserverExtension {
    name = "authkey";
    version = "3.0.3"; # authkey
    hash = "sha256-ZHBh4xhbAegNsM3f6cLHkcuiZsnxklJJS9ZiarZBlYM="; # authkey
  };

  cas = mkGeoserverExtension {
    name = "cas";
    version = "3.0.3"; # cas
    hash = "sha256-IPT/g50zK85aXha+E9MlwgHridB0Ru51maF/KMK818s="; # cas
  };

  charts = mkGeoserverExtension {
    name = "charts";
    version = "3.0.3"; # charts
    hash = "sha256-AdZWmehUy1KYruV6xqsaOP5/x1GXkcO8SzViJH0PXGg="; # charts
  };

  control-flow = mkGeoserverExtension {
    name = "control-flow";
    version = "3.0.3"; # control-flow
    hash = "sha256-Eyu9MdfiPPuj/u0LoHBylFN/YS1Gd7gT37Izhtyc1Jo="; # control-flow
  };

  css = mkGeoserverExtension {
    name = "css";
    version = "3.0.3"; # css
    hash = "sha256-ZDIx6euEcoGmXE3kkb8CK7O5nimdmSCNVIvtx0zjdMk="; # css
  };

  csw = mkGeoserverExtension {
    name = "csw";
    version = "3.0.3"; # csw
    hash = "sha256-/VtjWhJpqBBmK/hoWE5ifBczMP+doHc31+8Gkp5UBfE="; # csw
  };

  csw-iso = mkGeoserverExtension {
    name = "csw-iso";
    version = "3.0.3"; # csw-iso
    hash = "sha256-yCdUCuRhXgavCulyzPv6rh9cisoMeeshSsZDk9k1pYM="; # csw-iso
  };

  db2 = mkGeoserverExtension {
    name = "db2";
    version = "3.0.3"; # db2
    hash = "sha256-6CddFucNnfpphyX0S3otVY63UzLoeL/c++v7KOa9ZRE="; # db2
  };

  # Needs wps extension.
  dxf = mkGeoserverExtension {
    name = "dxf";
    version = "3.0.3"; # dxf
    hash = "sha256-ghoBRrpBslnndgKYqbX/WbKBDJN21JC4r6ABzbYum24="; # dxf
  };

  excel = mkGeoserverExtension {
    name = "excel";
    version = "3.0.3"; # excel
    hash = "sha256-fgw7vwKgi5N2hvQQSdrAMa8masOB1ip+DbXHhN6ETYE="; # excel
  };

  feature-pregeneralized = mkGeoserverExtension {
    name = "feature-pregeneralized";
    version = "3.0.3"; # feature-pregeneralized
    hash = "sha256-9CQA/PySpFmSFdXHE56EGx10jRbpZZcen0ApGRlpkY4="; # feature-pregeneralized
  };

  # Note: The extension name ("gdal") clashes with pkgs.gdal.
  gdal = mkGeoserverExtension {
    name = "gdal";
    version = "3.0.3"; # gdal
    buildInputs = [ pkgs.gdal ];
    hash = "sha256-AXHxNV4krzKEqMnXBwLa0Cw9UYUKUfBWtRaszaX9eCI="; # gdal
  };

  geopkg-output = mkGeoserverExtension {
    name = "geopkg-output";
    version = "3.0.3"; # geopkg-output
    hash = "sha256-V9FWfeRclfYuU/rmXmLMM00nE9NcMksR+Vmf2B9Mops="; # geopkg-output
  };

  grib = mkGeoserverExtension {
    name = "grib";
    version = "3.0.3"; # grib
    hash = "sha256-0dcq9rZD6OeFF4ex437Nmxf5MdfE704QsMEsYFcJdKU="; # grib
    buildInputs = [ netcdf ];
  };

  gwc-s3 = mkGeoserverExtension {
    name = "gwc-s3";
    version = "3.0.3"; # gwc-s3
    hash = "sha256-7pp8iC5GTIkkqtl/x8MIUP72yospPNS6PkUrjX7xEJE="; # gwc-s3
  };

  iau = mkGeoserverExtension {
    name = "iau";
    version = "3.0.3"; # iau
    hash = "sha256-/gq2pywRfkkLGYxbSfpGFwXx1l/t2Xfl5vcoQq/EQgw="; # iau
  };

  image = mkGeoserverExtension {
    name = "image";
    version = "3.0.3"; # image
    hash = "sha256-C3wVcrTJUFrR29ECbxv7fAMlxqrXOepOki8SHFfVhWY="; # image
  };

  importer = mkGeoserverExtension {
    name = "importer";
    version = "3.0.3"; # importer
    hash = "sha256-Pu8T30Vj0l6TrhaaPcujZSSVoEW9HFDgGOirjXmDSx4="; # importer
  };

  inspire = mkGeoserverExtension {
    name = "inspire";
    version = "3.0.3"; # inspire
    hash = "sha256-j+0rtzxkx9E5shhbhQQpxyq4ScBNJoQLsDw+GsLFKOg="; # inspire
  };

  # only sun jp2k is supported at the moment, not kakadu
  # see https://docs.geoserver.org/main/en/user/extensions/jp2k/
  jp2k = mkGeoserverExtension {
    name = "jp2k";
    version = "3.0.3"; # jp2k
    hash = "sha256-qJIh798ELDKt+kY6+sk+UVNPzP2jVXVzA7yZd/v78aA="; # jp2k
  };

  kml = mkGeoserverExtension {
    name = "kml";
    version = "3.0.3"; # inspire
    hash = "sha256-VLqjwkTOOglRgaMiw30SgDI0DnhiZjy2pYZ38pri7Mo="; # kml
  };

  # Throws "java.lang.UnsatisfiedLinkError: 'void org.libjpegturbo.turbojpeg.TJDecompressor.init()'"
  # as of 2.28.1.
  # As of 3.0.0, loads correctly, but logs show:
  # WARN   [turbojpeg.TurboJPEGMapResponse] - The turbo jpeg encoder is not available, check the native libs installation
  # NOTE: When re-enabling this, RE-ENABLE THE CORRESPONDING TEST, TOO! (See tests/geoserver.nix)
  #libjpeg-turbo = mkGeoserverExtension {
  #  name = "libjpeg-turbo";
  #  version = "3.0.3"; # libjpeg-turbo
  #  hash = "sha256-KYUhWO1QNyOYfeNndu82ZYvoa4uWgjaoA6v31DkcvTU="; # libjpeg-turbo
  #  buildInputs = [ libjpeg ];
  #};

  mapml = mkGeoserverExtension {
    name = "mapml";
    version = "3.0.3"; # mapml
    hash = "sha256-SbPQXEkFZwhBs3t3yH0HYjkrTL71bAzFYx8RfSq2yJE="; # mapml
  };

  mbstyle = mkGeoserverExtension {
    name = "mbstyle";
    version = "3.0.3"; # mbstyle
    hash = "sha256-Vnm4MXOQU+xzS65bodVJjEFh+mcH0fC1UwBPYTfONn8="; # mbstyle
  };

  metadata = mkGeoserverExtension {
    name = "metadata";
    version = "3.0.3"; # metadata
    hash = "sha256-rtx5+ntTD+tWArNvH8catRxPGPnTPj9tqK0z0IKKg18="; # metadata
  };

  mongodb = mkGeoserverExtension {
    name = "mongodb";
    version = "3.0.3"; # mongodb
    hash = "sha256-lZ5R0LDZCSmnzIvwjitieWHjO2zE6WuqkTe2cQI6gsc="; # mongodb
  };

  monitor = mkGeoserverExtension {
    name = "monitor";
    version = "3.0.3"; # monitor
    hash = "sha256-JL3Mu3mwrwi5MA5cRofiKIxmq+HVqzPlf56hoN8kXrU="; # monitor
  };

  mysql = mkGeoserverExtension {
    name = "mysql";
    version = "3.0.3"; # mysql
    hash = "sha256-oFxI4X9GFdWN4lECF4WgAL2rTUqbdfoOuGMuoaBaX60="; # mysql
  };

  netcdf = mkGeoserverExtension {
    name = "netcdf";
    version = "3.0.3"; # netcdf
    hash = "sha256-SdXNToTVI+ORQbW0Ple4OonN0eeFa9tqaSjKV/g7EHs="; # netcdf
    buildInputs = [ netcdf ];
  };

  netcdf-out = mkGeoserverExtension {
    name = "netcdf-out";
    version = "3.0.3"; # netcdf-out
    hash = "sha256-/gDLr0IWZ0cEA66hWljpkpw+q2snBar2ndVOofvGTbc="; # netcdf-out
    buildInputs = [ netcdf ];
  };

  ogcapi-features = mkGeoserverExtension {
    name = "ogcapi-features";
    version = "3.0.3"; # ogcapi-features
    # buildInputs = [ pkgs.gdal ];
    hash = "sha256-oVuf8J2DJI5bMKlRDtwyKNXlqj8ty2rPKqM/qRcEFSs="; # ogcapi-features
  };

  ogr-wfs = mkGeoserverExtension {
    name = "ogr-wfs";
    version = "3.0.3"; # ogr-wfs
    buildInputs = [ pkgs.gdal ];
    hash = "sha256-4KSXpjTSvV1rZtg6XU91A45nF9U8XML/QgNUnUDyJU0="; # ogr-wfs
  };

  # Needs ogr-wfs extension.
  ogr-wps = mkGeoserverExtension {
    name = "ogr-wps";
    version = "3.0.3"; # ogr-wps
    # buildInputs = [ pkgs.gdal ];
    hash = "sha256-gVvZbHSDtIcuLIiJ/xELkn0+z8Rp37X6EEs92W2P9QE="; # ogr-wps
  };

  oracle = mkGeoserverExtension {
    name = "oracle";
    version = "3.0.3"; # oracle
    hash = "sha256-EJQnH3tZhaH23pAFrRX2x7o+E+oD5jDpGV8yvEFLnP4="; # oracle
  };

  params-extractor = mkGeoserverExtension {
    name = "params-extractor";
    version = "3.0.3"; # params-extractor
    hash = "sha256-MM0wB2LlF9/sUxnSlnGaZHNeHy7a+IXGX+28DftwI48="; # params-extractor
  };

  printing = mkGeoserverExtension {
    name = "printing";
    version = "3.0.3"; # printing
    hash = "sha256-kTuuYczRg07DfYT+T+V1LX/ndxwov5siKOwEbbWc0aA="; # printing
  };

  pyramid = mkGeoserverExtension {
    name = "pyramid";
    version = "3.0.3"; # pyramid
    hash = "sha256-1wff7CqU5UfqurSNGQlNqNB1oNi1XNvlUfA6SULw/f4="; # pyramid
  };

  querylayer = mkGeoserverExtension {
    name = "querylayer";
    version = "3.0.3"; # querylayer
    hash = "sha256-otwOnO/iwJotrU7nS/jScCSo/TGKK37BxZ+rm1508RA="; # querylayer
  };

  rat = mkGeoserverExtension {
    name = "rat";
    version = "3.0.3"; # sldservice
    hash = "sha256-birVVz84tiONFQSvUQpEYV95Yi+XEv1Fe9u+d/s+6cs="; # sldservice
  };

  sec-oidc = mkGeoserverExtension {
    name = "sec-oidc";
    version = "3.0.3"; # sldservice
    hash = "sha256-SzbSYTxEkO9mC+mVIyQmejXwJd0MrdFilibutGeBAuo="; # sec-oidc
  };

  sldservice = mkGeoserverExtension {
    name = "sldservice";
    version = "3.0.3"; # sldservice
    hash = "sha256-gUabn1dmQLmRZ+UD8ZrNEHYEds0ILMimdhb7mNwskGw="; # sldservice
  };

  sqlserver = mkGeoserverExtension {
    name = "sqlserver";
    version = "3.0.3"; # sqlserver
    hash = "sha256-spHaQsuh65kvD0AVF5t2rXTgJ/dmUR593IYDWIiVOxw="; # sqlserver
  };

  vectortiles = mkGeoserverExtension {
    name = "vectortiles";
    version = "3.0.3"; # vectortiles
    hash = "sha256-ae+YfsuxlEr5Na50PMrwJ+0OC+cplUhuoUxttpXPv1A="; # vectortiles
  };

  wcs1_0 = mkGeoserverExtension {
    name = "wcs1_0";
    version = "3.0.3"; # wcs1_0
    hash = "sha256-sH013eC3gQP0UYRuOpmwq6mMtam+sR9cU34mQMpHxGQ="; # wcs1_0
  };

  wcs1_1 = mkGeoserverExtension {
    name = "wcs1_1";
    version = "3.0.3"; # wcs1_1
    hash = "sha256-ZiCwutwvbAJLbpSlijbOW6OTkmwPB8wWajZe3GMkvjE="; # wcs1_1
  };

  wcs2_0-eo = mkGeoserverExtension {
    name = "wcs2_0-eo";
    version = "3.0.3"; # wcs2_0-eo
    hash = "sha256-NklnbbKHjP1Fq9EmTyO/ACVZp3NxsNSyBbHxedkhgRk="; # wcs2_0-eo
  };

  web-resource = mkGeoserverExtension {
    name = "web-resource";
    version = "3.0.3"; # web-resource
    hash = "sha256-Lfuvn7Ai5EXJ2aXu9OhxlkS8ALeYTf2AEl/EcoKylnU="; # web-resource
  };

  wmts-multi-dimensional = mkGeoserverExtension {
    name = "wmts-multi-dimensional";
    version = "3.0.3"; # wmts-multi-dimensional
    hash = "sha256-Q6EqsLrAIChUPA4QashfNROXZJD1xd93rMiCuczEX7A="; # wmts-multi-dimensional
  };

  wps = mkGeoserverExtension {
    name = "wps";
    version = "3.0.3"; # wps
    hash = "sha256-dQyIZnjFhTPOWeuA0P6NLTsv8AXdiwgYBjIHLGFV6wI="; # wps
  };

  # Needs hazelcast (https://github.com/hazelcast/hazelcast (?)) which is not
  # available in nixpgs as of 2024/01.
  #wps-cluster-hazelcast = mkGeoserverExtension {
  #  name = "wps-cluster-hazelcast";
  #  version = "3.0.3"; # wps-cluster-hazelcast
  #  hash = "sha256-bVRflBPh1ELnUgUTLtDxVCjf69lwEW27bWboULpdnlg="; # wps-cluster-hazelcast
  #};

  wps-download = mkGeoserverExtension {
    name = "wps-download";
    version = "3.0.3"; # wps-download
    hash = "sha256-23VDENy2nfV1EoXPfhaAmR7BF5ROeTLsZ9ThVS7QHgo="; # wps-download
  };

  wps-excel = mkGeoserverExtension {
    name = "wps-excel";
    version = "3.0.3"; # wps-excel
    hash = "sha256-AQMWtJVxRYfR8etiyf7s1OfulcwVGQzhlvH1telzjmM="; # wps-excel
  };

  # Needs Postrgres configuration or similar.
  # See https://docs.geoserver.org/main/en/user/extensions/wps-jdbc/index.html
  wps-jdbc = mkGeoserverExtension {
    name = "wps-jdbc";
    version = "3.0.3"; # wps-jdbc
    hash = "sha256-81Pm6e8mBHrrRhNPAT/xS3NvDPcAnOXX4IZ997Cq910="; # wps-jdbc
  };

  ysld = mkGeoserverExtension {
    name = "ysld";
    version = "3.0.3"; # ysld
    hash = "sha256-XW4LS4gwvnmKJryJcrLVtT4CwEq/XkKFf7YluIYTrZI="; # ysld
  };

}
