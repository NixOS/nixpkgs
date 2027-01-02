{
  lib,
  stdenv,
  fetchurl,
  libxt,
  libxft,
  libxext,
  libxaw,
  libx11,
  libsm,
  libice,
  xorgproto,
  luit,
  bashNonInteractive,
  ncurses,
  freetype,
  fontconfig,
  pkg-config,
  makeWrapper,
  patsh,
  nixosTests,
  pkgsCross,
  gitUpdater,
  enableDecLocator ? true,
  glibc,
  gnused,
  xmessage,
  gawk,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xterm";
  version = "414";

  src = fetchurl {
    urls = [
      "https://invisible-island.net/archives/xterm/xterm-${finalAttrs.version}.tgz"
      "https://invisible-mirror.net/archives/xterm/xterm-${finalAttrs.version}.tgz"
    ];
    hash = "sha256-HFGzH6BeB8xNnxjXKxzrXLe+u2V1EY+Z5v4lOUZ60rQ=";
  };

  patches = [ ./sixel-256.support.patch ];

  strictDeps = true;

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    fontconfig
    patsh
  ];

  buildInputs = [
    libxaw
    xorgproto
    libxt
    libxext
    libx11
    libsm
    libice
    ncurses
    freetype
    libxft
    luit
    # for `patchShebangs`
    bashNonInteractive
    # for patsh
    gnused
    gawk
    xmessage
  ]
  ++ lib.optionals stdenv.hostPlatform.isGnu [
    glibc
  ];

  configureFlags = [
    "--enable-wide-chars"
    "--enable-256-color"
    "--enable-sixel-graphics"
    "--enable-regis-graphics"
    "--enable-load-vt-fonts"
    "--enable-i18n"
    "--enable-doublechars"
    "--enable-luit"
    "--enable-mini-luit"
    "--with-tty-group=tty"
    "--with-app-defaults=$(out)/lib/X11/app-defaults"
  ]
  ++ lib.optional enableDecLocator "--enable-dec-locator";

  env = {
    # Work around broken "plink.sh".
    NIX_LDFLAGS = "-lXmu -lXt -lICE -lX11 -lfontconfig";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isMusl {
    # Various symbols missing without this define: TAB3, NLDLY, CRDLY, BSDLY, FFDLY, CBAUD
    NIX_CFLAGS_COMPILE = "-D_GNU_SOURCE";
  };

  # Hack to get xterm built with the feature of releasing a possible setgid of 'utmp',
  # decided by the sysadmin to allow the xterm reporting to /var/run/utmp
  # If we used the configure option, that would have affected the xterm installation,
  # (setgid with the given group set), and at build time the environment even doesn't have
  # groups, and the builder will end up removing any setgid.
  postConfigure = ''
    echo '#define USE_UTMP_SETGID 1'
  '';

  enableParallelBuilding = true;

  postInstall = ''
    for wrapper in $out/bin/{u,koi8r}xterm; do
      patsh -f $wrapper -s ${builtins.storeDir} --path "$HOST_PATH"
      substituteInPlace $wrapper \
        --replace-fail "XTERM_PROGRAM=xterm" "XTERM_PROGRAM=$out/bin/xterm" \
      ${lib.optionalString stdenv.hostPlatform.isGnu ''
        --replace-fail "locale >/dev/null" "${lib.getExe' glibc "locale"} >/dev/null"
      ''}
    done

    for bin in $out/bin/*; do
      wrapProgram $bin --set XAPPLRESDIR $out/lib/X11/app-defaults/
    done

    install -D -t $out/share/applications xterm.desktop
    install -D -t $out/share/icons/hicolor/48x48/apps icons/xterm-color_48x48.xpm
  '';

  passthru = {
    tests = {
      customTest = nixosTests.xterm;
      standardTest = nixosTests.terminal-emulators.xterm;
      musl = pkgsCross.musl64.xterm;
    };

    updateScript = gitUpdater {
      # No nicer place to find latest release.
      url = "https://github.com/ThomasDickey/xterm-snapshots.git";
      rev-prefix = "xterm-";
      # Tags that end in letters are unstable
      ignoredVersions = "[a-z]$";
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Terminal emulator for the X Window System";
    longDescription = ''
      The xterm program is a terminal emulator for the X Window System. It
      provides DEC VT102/VT220 and selected features from higher-level
      terminals such as VT320/VT420/VT520 (VTxxx). It also provides Tektronix
      4014 emulation for programs that cannot use the window system directly.
      If the underlying operating system supports terminal resizing
      capabilities (for example, the SIGWINCH signal in systems derived from
      4.3bsd), xterm will use the facilities to notify programs running in the
      window whenever it is resized.
    '';
    homepage = "https://invisible-island.net/xterm";
    license = lib.licenses.mit;
    platforms = with lib.platforms; linux ++ darwin;
    changelog = "https://invisible-island.net/xterm/xterm.log.html#xterm_${finalAttrs.version}";
    mainProgram = "xterm";
    maintainers = [ lib.maintainers.booxter ];
  };
})
