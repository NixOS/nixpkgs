{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  pkg-config,
  texinfo,
  cairo,
  gd,
  libcerf,
  pango,
  readline,
  zlib,
  withTeXLive ? false,
  texliveSmall,
  withLua ? false,
  lua5_2_compat,
  withCaca ? false,
  libcaca,
  libx11,
  libxt,
  libxpm,
  libxaw,
  aquaterm ? false,
  withWxGTK ? false,
  wxwidgets_3_2,
  fontconfig,
  gnused,
  coreutils,
  withQt ? false,
  qt5,
  pkgsBuildBuild,
}:

let
  lua = lua5_2_compat;
  withX = !aquaterm && !stdenv.hostPlatform.isDarwin;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "gnuplot";
  version = "6.0.6";

  src = fetchurl {
    url = "mirror://sourceforge/gnuplot/gnuplot-${finalAttrs.version}.tar.gz";
    hash = "sha256-nTnYSZyVM1UBRAkjdarEW6i/DBjJzuUIl/5BG22TAE4=";
  };

  outputs = [
    "out"
    "info"
  ];

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    texinfo
    pkgsBuildBuild.emacs-nox # plain emacs-nox fails to build in cross setup
  ]
  ++ lib.optionals withQt [
    qt5.qttools
    qt5.wrapQtAppsHook
  ];

  buildInputs = [
    cairo
    gd
    libcerf
    pango
    readline
    zlib
  ]
  ++ lib.optional withTeXLive texliveSmall
  ++ lib.optional withLua lua
  ++ lib.optional withCaca libcaca
  ++ lib.optionals withX [
    libx11
    libxpm
    libxt
    libxaw
  ]
  ++ lib.optionals withQt [
    qt5.qtbase
    qt5.qtsvg
  ]
  ++ lib.optional withWxGTK wxwidgets_3_2;

  postPatch = ''
    # lrelease is in qttools, not in qtbase.
    sed -i configure -e 's|''${QT5LOC}/lrelease|lrelease|'
  '';

  configureFlags = [
    (if withX then "--with-x" else "--without-x")
    (if withQt then "--with-qt=qt5" else "--without-qt")
    (if aquaterm then "--with-aquaterm" else "--without-aquaterm")
    "--with-bitmap-terminals"
  ]
  ++ lib.optional withCaca "--with-caca"
  ++ lib.optional withTeXLive "--with-texdir=${placeholder "out"}/share/texmf/tex/latex/gnuplot";

  env = lib.optionalAttrs (stdenv.hostPlatform.isDarwin && withQt) {
    CXXFLAGS = "-std=c++11";
  };

  # we'll wrap things ourselves
  dontWrapGApps = true;
  dontWrapQtApps = true;

  postInstall = ''
    make -C docs install-info
  ''
  # binary wrappers don't support --run
  + lib.optionalString withX ''
    wrapProgramShell $out/bin/gnuplot \
       --prefix PATH : '${
         lib.makeBinPath [
           gnused
           coreutils
           fontconfig.bin
         ]
       }' \
       "''${gappsWrapperArgs[@]}" \
       "''${qtWrapperArgs[@]}" \
       --run '. ${./set-gdfontpath-from-fontconfig.sh}'
  '';

  # When cross-compiling, don't build demos and docs (except info - see above).
  # Inspiration taken from https://sourceforge.net/p/gnuplot/gnuplot-main/merge-requests/10/
  makeFlags = lib.optionals (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    "-C src"
  ];

  enableParallelBuilding = true;

  meta = {
    homepage = "http://www.gnuplot.info/";
    description = "Portable command-line driven graphing utility for many platforms";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = lib.licenses.gnuplot;
    maintainers = with lib.maintainers; [
      xiaoxiangmoe
      wentasah
    ];
    mainProgram = "gnuplot";
  };
})
