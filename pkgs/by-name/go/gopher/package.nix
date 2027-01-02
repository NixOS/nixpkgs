{
  lib,
  stdenv,
  fetchFromGitHub,
  ncurses,
  check,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gopher";
  version = "4.0.0";

  src = fetchFromGitHub {
    owner = "jgoerzen";
    repo = "gopher";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-Hgo6I7Wz49SKQ1QM3CvpNF+gi+O4XNxi8NHlXlp3d9o=";
  };

  buildInputs = [ ncurses ];

  preConfigure = "export LIBS=-lncurses";

  # tests/unit/test_fileio.c:813:F:core:test_fork_failure:0: Assertion 'setrlimit(7, &old) == 0' failed: setrlimit(7, &old) == -1, 0 == 0
  doCheck = !stdenv.hostPlatform.isDarwin;
  __darwinAllowLocalNetworking = finalAttrs.doCheck;
  checkInputs = [ check ];

  meta = {
    homepage = "http://gopher.quux.org:70/devel/gopher";
    description = "Ncurses gopher client";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [ sternenseemann ];
  };
})
