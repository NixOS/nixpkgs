{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  gnutls,
  keyutils,
  glib,
  libnl,
  systemdLibs,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  nix-update-script,
  nixosTests,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ktls-utils";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "oracle";
    repo = "ktls-utils";
    rev = "ktls-utils-${finalAttrs.version}";
    hash = "sha256-xBh9iSmTf8YCfahWnJvDx/nvz91NFZ3AiJ2JYs+pMfY=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    gnutls
    keyutils
    glib
    libnl
  ];

  outputs = [
    "out"
    "man"
  ];

  configureFlags = lib.optionals withSystemd [ "--with-systemd" ];

  makeFlags = lib.optionals withSystemd [ "unitdir=$(out)/lib/systemd/system" ];

  doCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests.nixos = nixosTests.tlshd;
    tests.systemd-security = testers.systemdSecurity {
      unit = nixosTests.tlshd.nodes.server.systemd.units."tlshd.service".unit;
      maxExposure = 6.2;
    };
    services.default = {
      imports = [ (lib.modules.importApply ./service.nix { }) ];
      tlshd.package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "TLS handshake utilities for in-kernel TLS consumers";
    homepage = "https://github.com/oracle/ktls-utils";
    changelog = "https://github.com/oracle/ktls-utils/blob/${finalAttrs.src.rev}/NEWS";
    license = lib.licenses.gpl2Only;
    maintainers = [ ];
    mainProgram = "tlshd";
    platforms = lib.platforms.linux;
  };
})
