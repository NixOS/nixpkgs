{
  lib,
  stdenv,
  fetchurl,
  autoreconfHook,
  gnum4,
  iana-etc,
  libredirect,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "adns";
  version = "1.7.0";

  src = fetchurl {
    urls = [
      "https://www.chiark.greenend.org.uk/~ian/adns/ftp/adns-${finalAttrs.version}.tar.gz"
      "mirror://gnu/adns/adns-${finalAttrs.version}.tar.gz"
    ];
    hash = "sha256-L/q8SFO7HHDinmWF6hXf74sr24a2zKrQo7jJK11SbRs=";
  };

  patches = lib.optionals stdenv.hostPlatform.isDarwin [ ./darwin.patch ];

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    gnum4
  ];

  configureFlags = lib.optional stdenv.hostPlatform.isStatic "--disable-dynamic";

  enableParallelBuilding = true;

  # musl has a built-in protocol table. Static binaries cannot use
  # libredirect to provide /etc/protocols in the sandbox.
  doCheck = stdenv.hostPlatform.isMusl || !stdenv.hostPlatform.isStatic;
  nativeCheckInputs = lib.optional (!stdenv.hostPlatform.isMusl) libredirect.hook;

  preCheck =
    if stdenv.hostPlatform.isMusl then
      ''
        # Match musl's strerror messages in the recorded test output.
        substituteInPlace regress/case-{2ndservtcp,tcpautosysmissingserv}.out \
          --replace-fail "No route to host" "Host is unreachable"
        substituteInPlace regress/case-connfail.out \
          --replace-fail "Socket operation on non-socket" "Not a socket"
      ''
    else
      lib.optionalString finalAttrs.finalPackage.doCheck ''
        export NIX_REDIRECTS=/etc/protocols=${iana-etc}/etc/protocols
      '';

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    for prog in "$out"/bin/*; do
      "$prog" --version | grep -F "(GNU adns) ${finalAttrs.version}"
    done

    runHook postInstallCheck
  '';

  passthru.updateScript = gitUpdater {
    url = "https://www.chiark.greenend.org.uk/ucgi/~ianmdlvl/githttp/adns.git";
    rev-prefix = "adns-";
  };

  meta = {
    description = "Asynchronous DNS resolver library";
    homepage = "https://www.chiark.greenend.org.uk/~ian/adns/";
    license =
      with lib.licenses;
      AND [
        gpl3Plus
        # adns.h
        (OR [
          gpl3Plus
          lgpl2Plus
        ])
      ];
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = lib.platforms.unix;
  };
})
