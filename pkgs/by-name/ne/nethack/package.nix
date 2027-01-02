{
  stdenv,
  lib,
  fetchurl,
  coreutils,
  groff,
  ncurses,
  gzip,
  less,
  bash,
  buildPackages,
  x11Mode ? false,
  qtMode ? false,
  libxaw,
  libxext,
  libxpm,
  libxft,
  libuuid,
  fontconfig,
  bdftopcf,
  mkfontdir,
  xset,
  font-misc-misc,
  font-adobe-75dpi,
  pkg-config,
  qt5,
  copyDesktopItems,
  makeDesktopItem,
  includeTools ? false, # Used during cross compiling to build tool programs
}:

let
  hint =
    if stdenv.hostPlatform.isLinux then
      "linux.501"
    else if stdenv.hostPlatform.isDarwin then
      "macos.501"
    else
      "unix";
  userDir = "~/.config/nethack";
  binPath = lib.makeBinPath [
    coreutils
    less
  ];

  # The X11 interface loads core X bitmap fonts by XLFD: the "fixed" font for
  # the map and menus (the iso10646-1 variant is used for ENHANCED_SYMBOLS) and
  # adobe "times" for the tombstone. NixOS's X server doesn't have these on its
  # font path by default, so we make the launcher add them at startup, the same
  # way upstream's nethack.sh does for its own bundled font.
  x11FontPath = lib.concatStringsSep "," [
    "${font-misc-misc}/share/fonts/X11/misc"
    "${font-adobe-75dpi}/share/fonts/X11/75dpi"
  ];

  buildNethack = buildPackages.nethack.override { includeTools = true; };
in

stdenv.mkDerivation (finalAttrs: {
  version = "5.0.1";
  pname =
    if x11Mode then
      "nethack-x11"
    else if qtMode then
      "nethack-qt"
    else
      "nethack";

  src = fetchurl {
    url = "https://nethack.org/download/${finalAttrs.version}/nethack-${
      lib.replaceStrings [ "." ] [ "" ] finalAttrs.version
    }-src.tgz";
    hash = "sha256-TPIBvRhxrjEk0V6+fUGJrwOgkJoTpST0Ljg+b7YQdF4=";
  };

  buildInputs = [
    ncurses
    libuuid
  ]
  ++ lib.optionals x11Mode [
    libxaw
    libxext
    libxpm
    libxft
    fontconfig
  ]
  ++ lib.optionals qtMode [
    gzip
    qt5.qtbase.bin
    qt5.qtmultimedia.bin
  ];

  nativeBuildInputs = [
    copyDesktopItems
    groff
    pkg-config
  ]
  ++ lib.optionals x11Mode [
    mkfontdir
    bdftopcf
  ]
  ++ lib.optionals qtMode [
    mkfontdir
    qt5.qtbase.dev
    qt5.qtmultimedia.dev
    qt5.wrapQtAppsHook
    bdftopcf
  ];

  makeFlags = [
    "PREFIX=$(out)"
    "HACKDIR=$(PREFIX)/games/lib/nethackdir"
    "SHELLDIR=$(PREFIX)/games"
    "WANT_SOURCE_INSTALL=1"
    "WANT_WIN_TTY=1"
    "WANT_WIN_CURSES=1"
    "WANT_DEFAULT=curses"
  ]
  ++ lib.optionals x11Mode [
    "WANT_WIN_X11=1"
    "WANT_DEFAULT=X11"
  ]
  ++ lib.optionals qtMode [
    "WANT_WIN_QT=1"
    "WANT_DEFAULT=Qt"
  ];

  postPatch = ''
    sed -e '/^ *cd /d' -i sys/unix/nethack.sh
    sed -e '/rm -f $(MAKEDEFS)/d' -i sys/unix/Makefile.src
    sed \
      -e 's,^CFLAGS=-g,CFLAGS=,' \
      -e 's,/bin/gzip,${gzip}/bin/gzip,g' \
      -e 's,^WINTTYLIB=.*,WINTTYLIB=-lncurses,' \
      -e 's,NHCFLAGS+=-DCOMPRESS[^ ]*,NHCFLAGS+=-DCOMPRESS=\\"${gzip}/bin/gzip\\" \\\
        -DCOMPRESS_EXTENSION=\\".gz\\",' \
      -i sys/unix/hints/linux.501
    sed \
      -e 's,^CFLAGS+=-DCRASHREPORT,#CFLAGS+=-DCRASHREPORT,' \
      -e 's,^NHCFLAGS+=-DGREPPATH,#NHCFLAGS+=-DGREPPATH,' \
      -e 's,NHCFLAGS+=-DCOMPRESS[^ ]*,NHCFLAGS+=-DCOMPRESS=\\"${gzip}/bin/gzip\\" \\\
        -DCOMPRESS_EXTENSION=\\".gz\\",' \
      -i sys/unix/hints/macOS.501
    sed -e 's,/usr/bin/true,${coreutils}/bin/true,g' \
      -i sys/unix/hints/include/dirs-perms.501
    sed \
      -E 's/^(GDBPATH|GREPPATH)/#\1/' \
      -i sys/unix/sysconf
    sed -e '/define CHDIR/d' \
        -i include/config.h
    sed -e 's,AR=.*,AR := $(AR) rcu,' \
      -e 's,RANLIB=.*,RANLIB := $(RANLIB),' \
      -i nhlua/lua/src/Makefile
    # The check for libuuid doesn't work on nix, so, we skip it by
    # changing the NO_NHUUID test to fail. We then enable support
    # for libuuid by setting WANT_NHUUID=1 in the else condition.
    sed \
      -e 's,ifneq "$(NO_NHUUID)" "1",ifeq "$(NO_NHUUID)" "dummy",' \
      -e 's,WANT_NHUUID=0,WANT_NHUUID=1,' \
      -i sys/unix/hints/linux.501
    ${lib.optionalString qtMode ''
      sed \
        -e 's,^QTDIR *=.*,QTDIR=${qt5.qtbase.dev},' \
        -e 's,PKG_CONFIG_PATH=$(QTDIR)/lib/pkgconfig,,' \
      -i sys/unix/hints/linux.501
      sed \
        -e 's,^endif   # QTDIR,endif   # QTDIR \
              QTDIR=${qt5.qtbase.dev},' \
        -e 's,PKG_CONFIG_PATH=$(QTDIR)/lib/pkgconfig,,' \
        -i sys/unix/hints/macOS.501
    ''}
    ${lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform)
      # If we're cross-compiling, replace the paths to the data generation tools
      # with the ones from the build platform's nethack package, since we can't
      # run the ones we've built here.
      ''
        sed \
          -e 's, ../util/makedefs,,' \
          -e 's,\t../util/makedefs,\t${buildNethack}/libexec/nethack/makedefs,' \
          -e 's,\t../util/dlb,\t${buildNethack}/libexec/nethack/dlb,' \
          -e 's,../util/dlb cf nhdat,${buildNethack}/libexec/nethack/dlb cf nhdat,' \
          -e 's,\./tilemap,${buildNethack}/libexec/nethack/tilemap,' \
          -e 's,pkg-config,$(PKG_CONFIG),' \
          -i sys/unix/Makefile.*
        sed \
          -e 's,pkg-config,$(PKG_CONFIG),' \
          -i sys/unix/hints/linux.501
      ''
    }
  '';

  configurePhase = ''
    pushd sys/unix
    sh setup.sh hints/${hint}
    popd
  '';

  # https://github.com/NixOS/nixpkgs/issues/294751
  enableParallelBuilding = false;

  preFixup = lib.optionalString qtMode ''
    wrapQtApp "$out/games/nethack"
  '';

  postInstall = ''
    mkdir -p $out/games/lib/nethackuserdir
    for i in xlogfile logfile perm record save; do
      mv $out/games/lib/nethackdir/$i $out/games/lib/nethackuserdir
    done

    mkdir -p $out/bin
    cat <<EOF >$out/bin/nethack
    #! ${lib.getExe bash} -e
    PATH=${binPath}:\$PATH

    if [ ! -d ${userDir} ]; then
      mkdir -p ${userDir}
      cp -r $out/games/lib/nethackuserdir/* ${userDir}
      chmod -R +w ${userDir}
    fi

    RUNDIR=\$(mktemp -d)

    cleanup() {
      rm -rf \$RUNDIR${lib.optionalString x11Mode ''

        ${xset}/bin/xset -fp ${x11FontPath} >/dev/null 2>&1 || true''}
    }
    trap cleanup EXIT
    ${lib.optionalString x11Mode ''
      ${xset}/bin/xset +fp ${x11FontPath} >/dev/null 2>&1 || true
      ${xset}/bin/xset fp rehash >/dev/null 2>&1 || true
    ''}
    cd \$RUNDIR
    for i in ${userDir}/*; do
      ln -s \$i \$(basename \$i)
    done
    for i in $out/games/lib/nethackdir/*; do
      ln -s \$i \$(basename \$i)
    done
    set +e
    $out/games/nethack "\$@"
    if [[ \$? -gt 128 ]]; then
      echo "nethack exited abnormally, attempting to recover save file..."
      ./recover -d . ?lock.0
    fi
    EOF
    chmod +x $out/bin/nethack
    ${lib.optionalString x11Mode "mv $out/bin/nethack $out/bin/nethack-x11"}
    ${lib.optionalString qtMode "mv $out/bin/nethack $out/bin/nethack-qt"}
    ${lib.optionalString includeTools ''
      install -Dm 555 util/makedefs -t $out/libexec/nethack/
      install -Dm 555 util/dlb -t $out/libexec/nethack/
      install -Dm 555 util/tilemap -t $out/libexec/nethack/
    ''}
  '';

  desktopItems = lib.optionals (x11Mode || qtMode) [
    (makeDesktopItem {
      name = "NetHack";
      exec =
        if x11Mode then
          "nethack-x11"
        else if qtMode then
          "nethack-qt"
        else
          "nethack";
      icon = "nethack";
      desktopName = "NetHack";
      comment = "NetHack is a single player dungeon exploration game";
      categories = [
        "Game"
        "ActionGame"
      ];
    })
  ];

  meta = {
    description = "Rogue-like game";
    homepage = "http://nethack.org/";
    license = lib.licenses.ngpl;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ olduser101 ];
    mainProgram =
      if x11Mode then
        "nethack-x11"
      else if qtMode then
        "nethack-qt"
      else
        "nethack";
  };
})
