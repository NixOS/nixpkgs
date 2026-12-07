{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  openssl,
  nettle_4,
  expat,
  flex,
  libevent,
  bashNonInteractive,
  libsodium,
  protobufc,
  hiredis,
  python ? null,
  swig,
  dns-root-data,
  pkg-config,
  makeWrapper,
  symlinkJoin,
  bison,
  nixosTests,
  #
  # By default unbound will not be built with systemd support. Unbound is a very
  # common dependency. The transitive dependency closure of systemd also
  # contains unbound.
  # Since most (all?) (lib)unbound users outside of the unbound daemon usage do
  # not need the systemd integration it is likely best to just default to no
  # systemd integration.
  # For the daemon use-case, that needs to notify systemd, use `unbound-with-systemd`.
  #
  withSystemd ? false,
  systemdLibs ? null,
  # optionally support DNS-over-HTTPS as a server
  withDoH ? false,
  # optionally support DNS-over-QUIC as a server
  withDoQ ? false,
  withECS ? false,
  withDNSCrypt ? false,
  withDNSTAP ? false,
  withTFO ? false,
  withRedis ? false,
  # Avoid .lib depending on lib.getLib openssl
  # The build gets a little hacky, so in some cases we disable this approach.
  withSlimLib ? stdenv.hostPlatform.isLinux && !stdenv.hostPlatform.isMusl && !withDNSTAP && !withDoQ,
  # enable support for python plugins in unbound: note this is distinct from pyunbound
  # see https://unbound.docs.nlnetlabs.nl/en/latest/developer/python-modules.html
  withPythonModule ? false,
  # enable support for .so plugins
  withDynlibModule ? false,
  withLto ? !stdenv.hostPlatform.isStatic && !stdenv.hostPlatform.isMinGW,
  withMakeWrapper ? !stdenv.hostPlatform.isMinGW,
  libnghttp2,
  ngtcp2,

  # for passthru.updateScript
  nix-update-script,
  # for passthru.tests
  gnutls,
  versionCheckHook,
}:

assert lib.assertMsg (
  !withDoQ || lib.versionAtLeast openssl.version "3.5.0"
) "unbound: withDoQ requires OpenSSL with QUIC support (OpenSSL >= 3.5)";
stdenv.mkDerivation (finalAttrs: {
  pname = "unbound";
  version = "1.26.2";

  src = fetchFromGitHub {
    owner = "NLnetLabs";
    repo = "unbound";
    tag = "release-${finalAttrs.version}";
    hash = "sha256-2CcDPUwzBRjRFzkXVinc7N956Cieb5QSS3BqDfFGgz0=";
  };

  patches = [
    # Fix build with SWIG 4.5
    # FIXME: remove after update
    (fetchpatch {
      url = "https://github.com/NLnetLabs/unbound/commit/93a56205cfa6b9a6d34db7245aa71e5ca67d1fd7.diff";
      includes = [ "pythonmod/*" ];
      hash = "sha256-hHCFnoDgXUItZPSqP3pmdBz3GC/tujQrVND9LmMAf/8=";
    })
    # https://github.com/NLnetLabs/unbound/pull/1509
    ./nettle-4-compatibility.patch
  ];

  outputs = [
    "out"
    "lib"
    "man"
  ]; # "dev" would only split ~20 kB

  nativeBuildInputs =
    lib.optionals withMakeWrapper [ makeWrapper ]
    ++ lib.optionals withDNSTAP [ protobufc ]
    ++ [
      pkg-config
      flex
      bison
    ]
    ++ lib.optionals withPythonModule [
      python
      swig
    ];

  buildInputs = [
    openssl
    nettle_4
    expat
    libevent
    bashNonInteractive
  ]
  ++ lib.optionals withSystemd [ systemdLibs ]
  ++ lib.optionals withDNSTAP [ protobufc ]
  ++ lib.optionals withDoH [ libnghttp2 ]
  ++ lib.optionals withDoQ [ ngtcp2 ]
  ++ lib.optionals withPythonModule [ python ];

  strictDeps = true;

  enableParallelBuilding = true;

  configureFlags = [
    "--with-ssl=${openssl.dev}"
    "--with-libexpat=${expat.dev}"
    "--with-libevent=${libevent.dev}"
    "--localstatedir=/var"
    "--sysconfdir=/etc"
    "--sbindir=\${out}/bin"
    "--with-rootkey-file=${dns-root-data}/root.key"
    "--enable-pie"
    "--enable-relro-now"
  ]
  ++ lib.optionals (!withLto) [
    "--disable-flto"
  ]
  ++ lib.optionals withSystemd [
    "--enable-systemd"
  ]
  ++ lib.optionals withPythonModule [
    "--with-pythonmodule"
  ]
  ++ lib.optionals withDynlibModule [
    "--with-dynlibmodule"
  ]
  ++ lib.optionals withDoH [
    "--with-libnghttp2=${libnghttp2.dev}"
  ]
  ++ lib.optionals withDoQ [
    "--with-libngtcp2=${ngtcp2.dev}"
  ]
  ++ lib.optionals withECS [
    "--enable-subnet"
  ]
  ++ lib.optionals withDNSCrypt [
    "--enable-dnscrypt"
    "--with-libsodium=${
      symlinkJoin {
        name = "libsodium-full";
        paths = [
          libsodium.dev
          libsodium.out
        ];
      }
    }"
  ]
  ++ lib.optionals withDNSTAP [
    "--enable-dnstap"
  ]
  ++ lib.optionals withTFO [
    "--enable-tfo-client"
    "--enable-tfo-server"
  ]
  ++ lib.optionals withRedis [
    "--enable-cachedb"
    "--with-libhiredis=${hiredis}"
  ];

  env.PROTOC_C = lib.optionalString withDNSTAP "${protobufc}/bin/protoc-c";

  # Remove references to compile-time dependencies that are included in the configure flags
  postConfigure =
    let
      inherit (builtins) storeDir;
    in
    ''
      sed -E '/CONFCMDLINE/ s;${storeDir}/[a-z0-9]{32}-;${storeDir}/eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee-;g' -i config.h
    '';

  doCheck = true;

  postPatch = lib.optionalString withPythonModule ''
    substituteInPlace Makefile.in \
      --replace "\$(DESTDIR)\$(PYTHON_SITE_PKG)" "$out/${python.sitePackages}"
  '';

  installFlags = [ "configfile=\${out}/etc/unbound/unbound.conf" ];

  postInstall = ''
    make unbound-event-install
  ''
  + lib.optionalString withMakeWrapper ''
    wrapProgram $out/bin/unbound-control-setup \
      --prefix PATH : ${lib.makeBinPath [ openssl ]}
  ''
  + lib.optionalString (withMakeWrapper && withPythonModule) ''
    wrapProgram $out/bin/unbound \
      --prefix PYTHONPATH : "$out/${python.sitePackages}" \
      --argv0 $out/bin/unbound
  '';

  preFixup =
    lib.optionalString withSlimLib
      # Build libunbound again, but only against nettle instead of openssl.
      # This avoids gnutls.out -> unbound.lib -> lib.getLib openssl.
      ''
        appendToVar configureFlags "--with-nettle=${nettle_4.dev}"
        appendToVar configureFlags "--with-libunbound-only"
        configurePhase
        buildPhase
        if [ -n "$doCheck" ]; then
            checkPhase
        fi
        installPhase
      ''
    # get rid of runtime dependencies on $dev outputs
    + ''substituteInPlace "$lib/lib/libunbound.la" ''
    + lib.concatMapStrings (
      pkg:
      lib.optionalString (
        pkg ? dev
      ) " --replace '-L${pkg.dev}/lib' '-L${pkg.out}/lib' --replace '-R${pkg.dev}/lib' '-R${pkg.out}/lib'"
    ) (builtins.filter (p: p != null) finalAttrs.buildInputs);

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex=release-(.+)"
      ];
    };
    tests = {
      inherit gnutls;
      nixos-test = nixosTests.unbound;
      nixos-test-exporter = nixosTests.prometheus-exporters.unbound;
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Validating, recursive, and caching DNS resolver";
    license = lib.licenses.bsd3;
    homepage = "https://www.unbound.net";
    changelog = "https://github.com/NLnetLabs/unbound/releases/tag/release-${finalAttrs.version}";
    maintainers = with lib.maintainers; [ Scrumplex ];
    mainProgram = "unbound";
    platforms = with lib.platforms; unix ++ windows;
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "nlnetlabs" finalAttrs.version;
  };
})
