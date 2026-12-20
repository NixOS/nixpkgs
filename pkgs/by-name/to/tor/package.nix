{
  lib,
  callPackage,
  coreutils,
  gnugrep,
  stdenv,
  fetchurl,
  pkg-config,
  libevent,
  openssl,
  zlib,
  torsocks,
  libseccomp,
  systemdLibs,
  libcap,
  xz,
  zstd,
  scrypt,
  nixosTests,
  writeShellScript,
  versionCheckHook,
  makeSetupHook,
}:

let
  tor-client-auth-gen = writeShellScript "tor-client-auth-gen" ''
    PATH="${
      lib.makeBinPath [
        coreutils
        gnugrep
        openssl
      ]
    }"
    pem="$(openssl genpkey -algorithm x25519)"

    printf private_key=descriptor:x25519:
    echo "$pem" | grep -v " PRIVATE KEY" |
    base64 -d | tail --bytes=32 | base32 | tr -d =

    printf public_key=descriptor:x25519:
    echo "$pem" | openssl pkey -in /dev/stdin -pubout |
    grep -v " PUBLIC KEY" |
    base64 -d | tail --bytes=32 | base32 | tr -d =
  '';
in

stdenv.mkDerivation (finalAttrs: {
  pname = "tor";
  version = "0.4.9.18";

  src = fetchurl {
    url = "https://dist.torproject.org/tor-${finalAttrs.version}.tar.gz";
    hash = "sha256-1AMh47n63YeD4snRYGWGWS8sZRhLHG6B0fvj/Vhs3Fk=";
  };

  outputs = [
    "out"
    "geoip"
  ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libevent
    openssl
    zlib
    xz
    zstd
    scrypt
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libseccomp
    systemdLibs
    libcap
  ];

  patches = [ ./disable-monotonic-timer-tests.patch ];

  configureFlags =
    # allow inclusion of GPL-licensed code (needed for Proof of Work defense for onion services)
    # for more details see
    # https://gitlab.torproject.org/tpo/onion-services/onion-support/-/wikis/Documentation/PoW-FAQ#compiling-c-tor-with-the-pow-defense
    [ "--enable-gpl" ]
    ++
      # cross compiles correctly but needs the following
      lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [ "--disable-tool-name-check" ];

  env = lib.optionalAttrs stdenv.cc.isGNU {
    NIX_CFLAGS_LINK = "-lgcc_s";
  };

  postPatch = ''
    substituteInPlace contrib/client-tools/torify \
      --replace-fail 'command -v torsocks' 'true' \
      --replace-fail 'exec torsocks' 'exec ${torsocks}/bin/torsocks'

    patchShebangs ./scripts/maint/checkShellScripts.sh
  '';

  enableParallelBuilding = true;

  # disable tests on linux aarch32
  # https://gitlab.torproject.org/tpo/core/tor/-/issues/40912
  doCheck = !(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch32);

  # some tests (e.g. util/socketpair_ersatz) fail in the darwin sandbox otherwise.
  __darwinAllowLocalNetworking = true;

  postInstall = ''
    mkdir -p $geoip/share/tor
    mv $out/share/tor/geoip{,6} $geoip/share/tor
    rm -rf $out/share/tor
    ln -s ${tor-client-auth-gen} $out/bin/tor-client-auth-gen
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    tests = {
      inherit (nixosTests) tor;
      proxyHook = callPackage ./proxy-hook-tests.nix {
        tor = finalAttrs.finalPackage;
      };
    };
    updateScript = callPackage ./update.nix { };
    proxyHook = makeSetupHook {
      name = "tor-proxy-hook";
      substitutions = {
        grep = lib.getExe gnugrep;
        tee = lib.getExe' coreutils "tee";
        tor = lib.getExe finalAttrs.finalPackage;
      };
      meta.license = lib.licenses.mit;
    } ./proxy-hook.sh;
  };

  meta = {
    homepage = "https://www.torproject.org/";
    donationPage = "https://donate.torproject.org/";
    description = "Anonymizing overlay network";
    longDescription = ''
      Tor helps improve your privacy by bouncing your communications around a
      network of relays run by volunteers all around the world: it makes it
      harder for somebody watching your Internet connection to learn what sites
      you visit, and makes it harder for the sites you visit to track you. Tor
      works with many of your existing applications, including web browsers,
      instant messaging clients, remote login, and other applications based on
      the TCP protocol.
    '';
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "torproject" finalAttrs.version;
    license = with lib.licenses; [
      bsd3
      gpl3Only
    ];
    mainProgram = "tor";
    maintainers = with lib.maintainers; [
      thoughtpolice
      prusnak
      whispersofthedawn
    ];
    platforms = lib.platforms.unix;
  };
})
