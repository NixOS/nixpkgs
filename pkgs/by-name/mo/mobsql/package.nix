{
  lib,
  buildGoModule,
  fetchFromSourcehut,
  sqlite,
}:

buildGoModule (finalAttrs: {
  pname = "mobsql";
  version = "0.10.0";

  src = fetchFromSourcehut {
    owner = "~mil";
    repo = "mobsql";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Q0TMSomLDDivfDD4bDeirEpzRUuoJkC0Ph3XIhJ/dYw=";
  };
  vendorHash = "sha256-YqduGY9c4zRQscjqze3ZOAB8EYj+0/6V7NceRwLe3DY=";

  buildInputs = [ sqlite ];

  buildPhase = ''
    runHook preBuild
    go build -o $GOPATH/bin/mobsql\
      -tags=sqlite_math_functions,libsqlite3 cli/*.go
    runHook postBuild
  '';

  checkPhase = ''
    runHook preCheck
    HOME=$TMPDIR go test -tags=sqlite_math_functions,libsqlite3 ./...
    runHook postCheck
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    description = "GTFS to SQLite import utility";
    longDescription = ''
      Mobsql is a Go library and command-line application
      which facilitates loading one or multiple Mobility Database
      source GTFS feed archives into a SQLite database.
      Its internal SQLite schema mirrors GTFS's spec but adds a feed_id field
      to each table (thus allowing multiple feeds to be loaded
      to the database simultaneously).
    '';
    homepage = "https://git.sr.ht/~mil/mobsql";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.McSinyx ];
    mainProgram = "mobsql";
    platforms = lib.platforms.unix;
  };
})
