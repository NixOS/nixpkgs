{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  libtool,
  autoreconfHook,
  pcsclite,
  qrencode,
  python3,
  python3Packages,
  help2man,
}:

let
  pythonEnv = python3.withPackages (
    pp: with pp; [
      pyscard
      pycrypto
      pbkdf2
      pillow
      gnureadline
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "vsmartcard-vpcd";
  version = "0.10";

  src = fetchFromGitHub {
    owner = "frankmorgner";
    repo = "vsmartcard";
    tag = "virtualsmartcard-${finalAttrs.version}";
    hash = "sha256-+BrX2aqByUvIUbN4K+sdq9bH29FD2rtTt4q+URPgx7A=";
  };

  sourceRoot = "${finalAttrs.src.name}/virtualsmartcard";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    libtool
    pkg-config
    python3Packages.wrapPython
    help2man
  ];

  buildInputs = [
    pcsclite
    qrencode
    pythonEnv
  ];

  configureFlags = [
    # Interpreter of vicc
    "PYTHON=${pythonEnv}/bin/python"
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin "--enable-infoplist";

  postFixup = ''
    wrapPythonPrograms
  '';

  meta = {
    description = "Emulates a smart card and makes it accessible through PC/SC";
    homepage = "http://frankmorgner.github.io/vsmartcard/virtualsmartcard/README.html";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
    broken = stdenv.hostPlatform.isDarwin;
    maintainers = with lib.maintainers; [ stargate01 ];
  };
})
