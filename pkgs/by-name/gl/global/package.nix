{
  fetchurl,
  fetchpatch2,
  lib,
  stdenv,
  libtool,
  makeWrapper,
  bashNonInteractive,
  coreutils,
  ctags,
  ncurses,
  python3Packages,
  sqlite,
  universal-ctags,
}:

let
  pygments = python3Packages.pygments;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "global";
  version = "6.6.14";

  src = fetchurl {
    url = "mirror://gnu/global/global-${finalAttrs.version}.tar.gz";
    hash = "sha256-9uf9C2iu0pLoW7aGYWuvZVHVyUJK3N3KEdgIujGMsyA=";
  };

  patches = [
    # Fix for GCC 15 / C23, which interprets empty function parameter lists as
    # having no parameters instead of an unspecified signature.
    (fetchpatch2 {
      url = "https://src.fedoraproject.org/rpms/global/raw/5a1ababa270e571f3133c03edcdb0e65f95e763f/f/libdb-dbpanic-function-pointers.patch";
      hash = "sha256-o8u90h8ufF0Yr049fR9iMba+xq1tHXeiPdrHFSZMir0=";
    })
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    libtool
    makeWrapper
  ];

  buildInputs = [
    bashNonInteractive # Shebangs of globash, htags-server and the gtags scripts
    ncurses
    sqlite
  ];

  propagatedBuildInputs = [ pygments ];

  configureFlags = [
    "--with-ltdl-include=${libtool}/include"
    "--with-ltdl-lib=${libtool.lib}/lib"
    "--with-ncurses=${ncurses}"
    "--with-sqlite3"
    "--with-exuberant-ctags=${ctags}/bin/ctags"
    "--with-universal-ctags=${universal-ctags}/bin/ctags"
    "--with-posix-sort=${coreutils}/bin/sort"
  ];

  doCheck = true;

  postInstall = ''
    mkdir -p "$out/share/emacs/site-lisp"
    cp -v *.el "$out/share/emacs/site-lisp"

    wrapProgram $out/bin/gtags \
      --prefix PYTHONPATH : "$(toPythonPath ${pygments})"
    wrapProgram $out/bin/global \
      --prefix PYTHONPATH : "$(toPythonPath ${pygments})"
  '';

  meta = {
    description = "Source code tag system";
    longDescription = ''
      GNU GLOBAL is a source code tagging system that works the same way
      across diverse environments (Emacs, vi, less, Bash, web browser, etc).
      You can locate specified objects in source files and move there easily.
      It is useful for hacking a large project containing many
      subdirectories, many #ifdef and many main() functions.  It is similar
      to ctags or etags but is different from them at the point of
      independence of any editor.  It runs on a UNIX (POSIX) compatible
      operating system like GNU and BSD.
    '';
    homepage = "https://www.gnu.org/software/global/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      pSub
      peterhoeg
    ];
    platforms = lib.platforms.unix;
    changelog = "https://www.gnu.org/software/global/whatsnew.html";
  };
})
