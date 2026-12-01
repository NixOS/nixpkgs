{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  makeWrapper,
  zlib,
  lz4,
  expat,
  osmium-tool,
  aria2,
  bzip2,
  curl,
  getopt,
  gawk,
  gzip,
  logrotate,
  rsync,
  inotify-tools,
  bash,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "overpass-api";
  version = "0-unstable-2026-10-29";

  src = fetchFromGitHub {
    owner = "b1tw153";
    repo = "Overpass-API";
    rev = "fbb5726ad52ffb329002509e74b39fbbd10f804e";
    hash = "sha256-LotvpovLDnG2T2wxKb+uwB9qDbtTk3TnqpQVmvtlw30=";
  };

  strictDeps = true;
  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
  ];

  configureFlags = [
    "--enable-lz4"
  ];

  enableParallelBuilding = true;
  __structuredAttrs = true;
  sourceRoot = "/build/source/src";

  buildInputs = [
    zlib
    lz4
    expat
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/{bin,libexec/overpass/{cgi-bin,bin}}
    cp -r cgi-bin/* "$out/libexec/overpass/cgi-bin/"
    cp -r bin/* "$out/libexec/overpass/bin/"
    chmod +x $out/libexec/overpass/{cgi-bin,bin}/*
    cp bin/osm3s_query $out/bin/overpass_osm3s_query
    chmod +x $out/bin/overpass_osm3s_query

    makeWrapper $out/libexec/overpass/bin/import_osm_data.sh $out/bin/overpass_import_osm_data --prefix PATH : ${
      lib.makeBinPath [
        bash
        getopt
        osmium-tool
        aria2
        bzip2
        curl
      ]
    }
    makeWrapper $out/libexec/overpass/bin/download_clone.sh $out/bin/overpass_download_clone --prefix PATH : ${
      lib.makeBinPath [
        bash
        getopt
        aria2
        curl
        gawk
      ]
    }
    makeWrapper $out/libexec/overpass/bin/run_osm3s.sh $out/bin/overpass_run_osm3s --prefix PATH : ${
      lib.makeBinPath [
        bash
        getopt
        curl
        gawk
        gzip
        logrotate
        rsync
        inotify-tools
      ]
    }
    runHook postInstall
  '';

  passthru.tests.fulltest = import ./tests.nix {
    inherit testers;
    package = finalAttrs.finalPackage;
  };

  meta = {
    description = "API to perform queries on OpenStreetMap data";
    homepage = "https://github.com/b1tw153/Overpass-API";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.unix;
    mainProgram = "overpass_run_osm3s";
    maintainers = [ lib.maintainers.cfinn ];
  };
})
