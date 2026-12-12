{
  lib,
  stdenv,
  fetchFromGitHub,
  systemd,
  systemdSupport ? lib.meta.availableOn stdenv.hostPlatform systemd,
  fcgi,
  autoreconfHook,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fcgiwrap";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "gnosek";
    repo = "fcgiwrap";
    rev = finalAttrs.version;
    hash = "sha256-KSM4WcYh8oo8UpEE2QsR1Mo2Z4L0ev//GGd2tsIMd9g=";
  };

  env.NIX_CFLAGS_COMPILE = "-Wno-error=implicit-fallthrough";
  configureFlags = lib.optionals systemdSupport [
    "--with-systemd"
    "--with-systemdsystemunitdir=$(out)/etc/systemd/system"
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];
  buildInputs = lib.optionals systemdSupport [ systemd ] ++ [
    fcgi
  ];

  # systemd 230 no longer has libsystemd-daemon as a separate entity from libsystemd
  postPatch = ''
    substituteInPlace configure.ac --replace libsystemd-daemon libsystemd
  '';

  meta = {
    homepage = "https://github.com/gnosek/fcgiwrap";
    description = "Simple server for running CGI applications over FastCGI";
    maintainers = [ ];
    platforms = with lib.platforms; linux;
    license = lib.licenses.mit;
    mainProgram = "fcgiwrap";
  };
})
