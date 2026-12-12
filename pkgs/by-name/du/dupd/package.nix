{
  lib,
  stdenv,
  fetchFromGitHub,
  perl,
  which,
  openssl,
  sqlite,
}:

# Instead of writing directly into $HOME, we change the default db location
# from $HOME/.dupd_sqlite to $HOME/.cache/dupd.sqlite3

stdenv.mkDerivation (finalAttrs: {
  pname = "dupd";
  version = "1.7.3";

  src = fetchFromGitHub {
    owner = "jvirkki";
    repo = "dupd";
    rev = finalAttrs.version;
    sha256 = "sha256-ZiQroJ5fjBCIjU+M8KRA0N3Mrg9h0NVtfYUIS4cYyhw=";
  };

  postPatch = ''
    patchShebangs tests

    # tests need HOME to write the database
    export HOME=$TMPDIR

    mkdir -p $HOME/.cache

    for f in man/dupd man/dupd.1 src/main.c tests/test.56 tests/test.57 ; do
      substituteInPlace $f --replace .dupd_sqlite .cache/dupd.sqlite3
    done
  '';

  buildInputs = [
    openssl
    sqlite
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    perl
    which
  ];

  nativeCheckInputs = [
    sqlite # sqlite3 in tests/test.56
  ];

  makeFlags = [
    "INSTALL_PREFIX=$(out)"
  ];

  enableParallelBuilding = true;

  doCheck = true;

  meta = {
    description = "CLI utility to find duplicate files";
    homepage = "http://www.virkki.com/dupd";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ peterhoeg ];
    mainProgram = "dupd";
  };
})
