{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  openssl,
  ppp,
  systemd,
  systemdLibs,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  withPpp ? stdenv.hostPlatform.isLinux,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "openfortivpn";
  version = "1.24.2";

  src = fetchFromGitHub {
    owner = "adrienverge";
    repo = "openfortivpn";
    tag = "v${finalAttrs.version}";
    hash = "sha256-KeyZuIK2MSc6zO26u7BsZI/aViZtBkiZ9IXIGkhIOtw=";
  };

  # we cannot write the config file to /etc and as we don't need the file, so drop it
  postPatch = ''
    substituteInPlace Makefile.am \
      --replace '$(DESTDIR)$(confdir)' /tmp
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optional withSystemd systemdLibs
  ++ lib.optional withPpp ppp;

  configureFlags = [
    "--sysconfdir=/etc"
  ]
  ++ lib.optionals withSystemd [
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-resolvconf=${systemd}/bin/resolvconf"
  ]
  ++ lib.optional withPpp "--with-pppd=${ppp}/bin/pppd"
  # configure: error: cannot check for file existence when cross compiling
  ++ lib.optional (stdenv.hostPlatform != stdenv.buildPlatform) "--disable-proc";

  enableParallelBuilding = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Client for PPP+SSL VPN tunnel services";
    homepage = "https://github.com/adrienverge/openfortivpn";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ madjar ];
    platforms = with lib.platforms; linux ++ darwin;
    mainProgram = "openfortivpn";
  };
})
