{
  lib,
  stdenv,
  fetchFromSourcehut,
  bashNonInteractive,
  ncurses,
  boehmgc,
  gettext,
  libintl,
  zlib,
  sslSupport ? true,
  openssl,
  graphicsSupport ? !stdenv.hostPlatform.isDarwin,
  imlib2,
  x11Support ? graphicsSupport,
  libx11,
  mouseSupport ? !stdenv.hostPlatform.isDarwin,
  gpm-ncurses,
  perl,
  man,
  pkg-config,
  buildPackages,
  nixosTests,
  updateAutotoolsGnuConfigScriptsHook,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "w3m";
  version = "0.5.6";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "man"
  ];

  src = fetchFromSourcehut {
    owner = "~rkta";
    repo = "w3m";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VJztcvcmmA8f5RJ+NEYjPE8CGEfCRRjQ+fuF0UpY+sA=";
  };

  # updateAutotoolsGnuConfigScriptsHook necessary to build on FreeBSD native pending inclusion of
  # https://git.savannah.gnu.org/cgit/config.git/commit/?id=e4786449e1c26716e3f9ea182caf472e4dbc96e0
  nativeBuildInputs = [
    pkg-config
    gettext
    updateAutotoolsGnuConfigScriptsHook
  ];

  buildInputs = [
    # for patchShebangs of w3mdict.cgi
    bashNonInteractive
    ncurses
    boehmgc
    libintl
    zlib
  ]
  ++ lib.optional sslSupport openssl
  ++ lib.optional mouseSupport gpm-ncurses
  ++ lib.optional graphicsSupport imlib2
  ++ lib.optional x11Support libx11;

  configureFlags =
    let
      imageBackends = [ "fb" ] ++ lib.optional x11Support "x11";
    in
    [
      "--sysconfdir=/etc"
      "--with-termlib=ncurses"
      "--with-imagelib=imlib2"
      (lib.withFeature sslSupport "ssl")
      (lib.withFeature x11Support "x")
      (lib.enableFeatureAs graphicsSupport "image" (lib.concatStringsSep "," imageBackends))
    ]
    ++ lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
      "ac_cv_func_setpgrp_void=${lib.boolToYesNo (!stdenv.hostPlatform.isBSD)}"
    ];

  # The Makefiles hardcode AR=ar, so it has to be overridden on the command
  # line for cross-compilation.
  makeFlags = [
    "AR=${stdenv.cc.bintools.targetPrefix}ar"
    "mkdir_p=mkdir -p"
  ];

  env = {
    NIX_LDFLAGS = lib.optionalString stdenv.hostPlatform.isSunOS "-lsocket -lnsl";

    # we must set these so that the generated files (e.g. w3mhelp.cgi) contain
    # the correct paths.
    PERL = lib.getExe perl;
    MAN = lib.getExe man;
  };

  postPatch = lib.optionalString (stdenv.hostPlatform != stdenv.buildPlatform) ''
    ln -s ${lib.getExe finalAttrs.passthru.mktable} mktable
    # stop make from recompiling mktable
    sed -i -e 's!mktable.*:.*!mktable:!' Makefile.in
  '';

  preConfigure = ''
    substituteInPlace ./configure \
      --replace-fail "/lib /usr/lib /usr/local/lib /usr/ucblib /usr/ccslib /usr/ccs/lib /lib64 /usr/lib64" /no-such-path \
      --replace-fail /usr /no-such-path
  '';

  postInstall = lib.optionalString graphicsSupport ''
    ln -s $out/libexec/w3m/w3mimgdisplay $out/bin
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";

  passthru = {
    # mktable is run at build time to generate tables, so it must be built
    # for the build platform when cross-compiling.
    mktable = buildPackages.stdenv.mkDerivation {
      pname = "w3m-mktable";
      inherit (finalAttrs) version src;

      __structuredAttrs = true;
      strictDeps = true;

      nativeBuildInputs = [ pkg-config ];
      buildInputs = [ buildPackages.boehmgc ];

      makeFlags = [ "mktable" ];

      installPhase = ''
        runHook preInstall
        install -D mktable $out/bin/mktable
        runHook postInstall
      '';

      meta.mainProgram = "mktable";
    };

    tests = {
      inherit (nixosTests) w3m;
    };
  };

  meta = {
    homepage = "https://git.sr.ht/~rkta/w3m";
    changelog = "https://git.sr.ht/~rkta/w3m/tree/v${finalAttrs.version}/item/NEWS";
    description = "Text-mode web browser";
    maintainers = with lib.maintainers; [
      anthonyroussel
      toastal
    ];
    platforms = lib.platforms.unix;
    license = lib.licenses.mit;
    mainProgram = "w3m";
  };
})
