{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  libcap_ng,
  libnl,
  bashNonInteractive,
  lz4,
  lzo,
  openssl,
  pam,
  useSystemd ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  systemd,
  systemdLibs,
  update-systemd-resolved,
  pkcs11Support ? false,
  pkcs11helper,
  nixosTests,
  unixtools,
}:

let
  inherit (lib)
    optional
    optionals
    optionalString
    optionalAttrs
    ;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "openvpn";
  version = "2.7.10";

  strictDeps = true;
  __structuredAttrs = true;

  env = optionalAttrs useSystemd {
    SYSTEMD_ASK_PASSWORD = "${systemd}/bin/systemd-ask-password";
  };

  src = fetchurl {
    url = "https://swupdate.openvpn.net/community/releases/openvpn-${finalAttrs.version}.tar.gz";
    hash = "sha256-BYRhOt6Xpatnvz57mf6q9qcNUPiiYApmzDLtJFjWTWM=";
  };

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    unixtools.route
    unixtools.ifconfig
  ];

  buildInputs = [
    bashNonInteractive
    lz4
    lzo
    openssl
  ]
  ++ optionals stdenv.hostPlatform.isLinux [
    libcap_ng
    libnl
    pam
  ]
  ++ optional useSystemd systemdLibs
  ++ optional pkcs11Support pkcs11helper;

  configureFlags =
    optional useSystemd "--enable-systemd"
    ++ optional pkcs11Support "--enable-pkcs11"
    ++ optional stdenv.hostPlatform.isDarwin "--disable-plugin-auth-pam";

  # We used to vendor the update-systemd-resolved script inside libexec,
  # but a separate package was made, that uses libexec/openvpn. Copy it
  # into libexec in case any consumers expect it to be there even though
  # they should use the update-systemd-resolved package instead.
  postInstall = ''
    mkdir -p $out/share/doc/openvpn/examples
    cp -r sample/sample-{config-files,keys,scripts}/ $out/share/doc/openvpn/examples
  ''
  + optionalString useSystemd ''
    install -Dm555 -t $out/libexec ${update-systemd-resolved}/libexec/openvpn/*
  '';

  enableParallelBuilding = true;

  passthru.tests = {
    inherit (nixosTests) initrd-network-openvpn;
  };

  meta = {
    description = "Robust and highly flexible tunneling application";
    downloadPage = "https://openvpn.net/community-downloads/";
    homepage = "https://openvpn.net/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ peterhoeg ];
    platforms = lib.platforms.unix;
    mainProgram = "openvpn";
  };
})
