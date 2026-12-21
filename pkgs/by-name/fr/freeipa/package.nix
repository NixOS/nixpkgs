{
  stdenv,
  lib,
  fetchurl,
  pkg-config,
  autoconf,
  automake,
  krb5,
  openldap,
  popt,
  cyrus_sasl,
  curl,
  xmlrpc_c,
  ding-libs,
  p11-kit,
  gettext,
  nspr,
  nss,
  _389-ds-base,
  svrcore,
  libuuid,
  talloc,
  tevent,
  samba4,
  libunistring,
  libverto,
  libpwquality,
  systemdLibs,
  python3Packages,
  bind,
  sssd,
  jre,
  rhino,
  lesscpy,
  jansson,
  runtimeShell,
  versionCheckHook,
}:

let
  pythonInputs = with python3Packages; [
    distutils
    six
    python-ldap
    dnspython
    netaddr
    netifaces
    gssapi
    dogtag-pki
    pyasn1
    sssd
    cffi
    lxml
    dbus-python
    cryptography
    python-memcached
    qrcode
    pyusb
    yubico
    setuptools
    jinja2
    python-augeas
    samba
    ifaddr
  ];
  # NOTE: freeipa and sssd need to be built with the same version of python
  kerberos = krb5.override {
    withVerto = true;
  };
  sasl = cyrus_sasl;
  samba = samba4.override {
    enableLDAP = true;
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "freeipa";
  version = "4.13.7";

  src = fetchurl {
    url = "https://codeberg.org/freeipa/freeipa/releases/download/release-${
      lib.replaceStrings [ "." ] [ "-" ] finalAttrs.version
    }/freeipa-${finalAttrs.version}.tar.gz";
    hash = "sha256-dNsiSWzpiTcQ5/VSoHHX0oHpJP2rSaBjlHE8J4jOT9Y=";
  };

  nativeBuildInputs = [
    python3Packages.wrapPython
    jre
    rhino
    lesscpy
    automake
    autoconf
    gettext
    pkg-config
  ];

  buildInputs = [
    kerberos
    openldap
    popt
    sasl
    curl
    xmlrpc_c
    ding-libs
    p11-kit
    nspr
    nss
    _389-ds-base
    svrcore
    libuuid
    talloc
    tevent
    samba
    libunistring
    libverto
    systemdLibs
    bind
    libpwquality
    jansson
  ]
  ++ pythonInputs;

  postPatch = ''
    patchShebangs makeapi makeaci install/ui/util

    substituteInPlace ipasetup.py.in \
      --replace 'int(v)' 'int(v.replace("post", ""))'

    substituteInPlace client/ipa-join.c \
      --replace /usr/sbin/ipa-getkeytab $out/bin/ipa-getkeytab

    substituteInPlace ipaplatform/nixos/paths.py \
      --subst-var out \
      --subst-var-by bind ${bind.dnsutils} \
      --subst-var-by curl ${curl} \
      --subst-var-by kerberos ${kerberos}
  '';

  env.NIX_CFLAGS_COMPILE = "-I${_389-ds-base}/include/dirsrv";
  pythonPath = pythonInputs;

  # Building and installing the server fails with silent Rhino errors, skipping
  # for now. Need a newer Rhino version.
  #buildFlags = [ "client" "server" ]

  configureFlags = [
    "--with-systemdsystemunitdir=$out/lib/systemd/system"
    "--with-ipaplatform=nixos"
    "--disable-server"
  ];

  postInstall = ''
    echo "
     #!${runtimeShell}
     echo 'ipa-client-install is not available on NixOS. Please see security.ipa, instead.'
     exit 1
    " > $out/sbin/ipa-client-install
  '';

  postFixup = ''
    wrapPythonPrograms
    rm -rf $out/etc/ipa $out/var/lib/ipa-client/sysrestore
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgram = "${placeholder "out"}/bin/ipa";
  doInstallCheck = true;

  meta = {
    description = "Identity, Policy and Audit system";
    longDescription = ''
      IPA is an integrated solution to provide centrally managed Identity (users,
      hosts, services), Authentication (SSO, 2FA), and Authorization
      (host access control, SELinux user roles, services). The solution provides
      features for further integration with Linux based clients (SUDO, automount)
      and integration with Active Directory based infrastructures (Trusts).
    '';
    homepage = "https://www.freeipa.org/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      s1341
      benley
    ];
    platforms = lib.platforms.linux;
    mainProgram = "ipa";
  };
})
