{
  lib,
  stdenv,
  fetchFromGitHub,
  gitUpdater,
  testers,
  autoconf,
  automake,
  check,
  glib,
  libtool,
  openssl,
  pkg-config,
  valgrind,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sofia-sip";
  version = "1.13.19";

  src = fetchFromGitHub {
    owner = "freeswitch";
    repo = "sofia-sip";
    rev = "v${finalAttrs.version}";
    hash = "sha256-xiKlwZol+TaXhYXGm4AY8mO9hMIs6LZCX+ottDTz7IM=";
  };

  patches = [
    # Fix build of the tests with gcc 14 and later
    # https://github.com/freeswitch/sofia-sip/pull/295
    ./fix-incompatible-pointer-type-in-tests.patch

    # Disable some failing tests
    # https://github.com/freeswitch/sofia-sip/issues/234
    # run_addrinfo: Fails due to limited networking during build
    # torture_su_root: Aborts with: bit out of range 0 - FD_SETSIZE on fd_set
    # run_check_nta: Times out in client_2_1_1 test, which seems to test some connection protocol fallback thing
    # run_test_nta: "no valid IPv6 addresses available", likely due to no networking in sandbox
    # check_nua, check_sofia, test_nua: Times out no matter how much time is given to it
    ./2001-sofia-sip-Disable-some-tests.patch
  ];

  # This actually breaks these tests, leading to bash trying to execute itself
  # https://github.com/freeswitch/sofia-sip/issues/234
  #
  # check_nta, test_nta_api and test_nta fail to link, because nta.c calls
  # nua_client_intercept_query_results since https://github.com/freeswitch/sofia-sip/pull/290
  postPatch = ''
    substituteInPlace libsofia-sip-ua/nta/Makefile.am \
      --replace-fail 'TESTS_ENVIRONMENT =' '#TESTS_ENVIRONMENT =' \
      --replace-fail 'check_nta test_nta_api test_nta portbind' 'portbind' \
      --replace-fail 'run_test_nta_api' ""
  '';

  strictDeps = true;

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    pkg-config
  ];

  buildInputs = [
    glib
    openssl
  ];

  nativeCheckInputs = [
    valgrind
  ];

  checkInputs = [
    check
    zlib
  ];

  preConfigure = ''
    ./bootstrap.sh
  '';

  configureFlags = [
    (lib.strings.enableFeature true "expensive-checks")
  ];

  enableParallelBuilding = true;

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = true;
    };
    updateScript = gitUpdater {
      rev-prefix = "v";
    };
  };

  meta = {
    description = "Open-source SIP User-Agent library, compliant with the IETF RFC3261 specification";
    homepage = "https://github.com/freeswitch/sofia-sip";
    platforms = lib.platforms.unix;
    license = lib.licenses.lgpl2Plus;
    teams = [ lib.teams.ngi ];
    pkgConfigModules = [
      "sofia-sip-ua"
      "sofia-sip-ua-glib"
    ];
  };
})
