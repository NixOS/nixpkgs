{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "q-text-as-data";
  version = "3.1.6";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "harelba";
    repo = "q";
    rev = "v" + finalAttrs.version;
    sha256 = "sha256-hjVDGNclGrQrjp5olORACMeSn0zXD2Rp4AgbNg/+Mik=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    six
  ];

  doCheck = false;

  # Python project name is just "q".
  dontCheckPythonMetadata = true;

  patchPhase = ''
    # not considered good practice pinning in install_requires
    # rename package name to what we use
    substituteInPlace setup.py \
      --replace-fail 'six==' 'six>=' \
      --replace-fail "name='q'" "name='q-text-as-data'"
  '';

  meta = {
    description = "Run SQL directly on CSV or TSV files";
    longDescription = ''
      q is a command line tool that allows direct execution of SQL-like queries on CSVs/TSVs (and any other tabular text files).

      q treats ordinary files as database tables, and supports all SQL constructs, such as WHERE, GROUP BY, JOINs etc. It supports automatic column name and column type detection, and provides full support for multiple encodings.
    '';
    homepage = "http://harelba.github.io/q/";
    license = lib.licenses.gpl3;
    maintainers = [ lib.maintainers.taneb ];
    platforms = lib.platforms.all;
    mainProgram = "q";
  };
})
