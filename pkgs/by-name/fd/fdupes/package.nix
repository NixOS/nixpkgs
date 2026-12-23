{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  ncurses,
  pcre2,
  sqlite,
  makeBinaryWrapper,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fdupes";
  version = "2.5.2";

  src = fetchFromGitHub {
    owner = "adrianlopezroche";
    repo = "fdupes";
    rev = "v${finalAttrs.version}";
    hash = "sha256-tRy0yE+VUtF+osW/7Km3ghMq4WIevwgBRowK0hcu2+8=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    makeBinaryWrapper
  ];
  buildInputs = [
    ncurses
    pcre2
    sqlite
  ];

  # Make sure that the "help" command in interactive mode can find the manual
  # page.  This isn't necessary if fdupes can be found in `PATH`, as manpath(5)
  # means the path to the man page will be found automatically, but it is
  # required if it's run by specifying the full path to the executable or using
  # `nix run` or similar.
  postFixup = ''
    wrapProgram "$out"/bin/fdupes \
        --inherit-argv0 \
        --prefix MANPATH : "$out"/share/man
  '';

  meta = {
    description = "Identifies duplicate files residing within specified directories";
    longDescription = ''
      fdupes searches the given path for duplicate files.
      Such files are found by comparing file sizes and MD5 signatures,
      followed by a byte-by-byte comparison.
    '';
    homepage = "https://github.com/adrianlopezroche/fdupes";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.ameer ];
    platforms = lib.platforms.all;
    mainProgram = "fdupes";
  };
})
