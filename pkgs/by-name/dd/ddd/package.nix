{
  lib,
  stdenv,
  fetchurl,
  fontconfig,
  libxaw,
  desktopToDarwinBundle,
  motif,
  ncurses,
  libx11,
  libxext,
  libxft,
  libxpm,
  libxt,
  tinyxml-2,
  gdb,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ddd";
  version = "3.5.0";

  src = fetchurl {
    url = "mirror://gnu/ddd/ddd-${finalAttrs.version}.tar.gz";
    hash = "sha256-RYqgWPayh718N0Obu5tu7waN2uxwRvNOE+28F1JFak4=";
  };

  postPatch = ''
    substituteInPlace ddd/x11/Ddd.in \
      --replace-fail 'debuggerCommand:' 'debuggerCommand: ${gdb}/bin/gdb'
  '';

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  buildInputs = [
    fontconfig
    libxaw
    motif
    ncurses
    libx11
    libxext
    libxft
    libxpm
    libxt
    tinyxml-2
  ];

  # ioctl is not found without this flag. fixed in next release
  # Upstream issue ref: https://savannah.gnu.org/bugs/index.php?64188
  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin { NIX_CFLAGS_COMPILE = "-DHAVE_SYS_IOCTL_H"; };

  configureFlags = [
    "--enable-builtin-manual"
    "--enable-builtin-app-defaults"
  ];

  # From MacPorts: make will build the executable "ddd" and the X resource
  # file "Ddd" in the same directory, as HFS+ is case-insensitive by default
  # this will loosely FAIL
  makeFlags = [ "EXEEXT=exe" ];
  enableParallelBuilding = true;

  postInstall = ''
    mv $out/bin/dddexe $out/bin/ddd
    install -D icons/ddd.png $out/share/icons/hicolor/48x48/apps/ddd.png
  '';

  meta = {
    changelog = "https://www.gnu.org/software/ddd/news.html";
    description = "Graphical front-end for command-line debuggers";
    homepage = "https://www.gnu.org/software/ddd";
    license = lib.licenses.gpl3Only;
    mainProgram = "ddd";
    maintainers = with lib.maintainers; [
      emilytrau
      evanwporter
    ];
    platforms = lib.platforms.unix;
  };
})
