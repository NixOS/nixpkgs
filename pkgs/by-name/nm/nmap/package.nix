{
  lib,
  stdenv,
  pkgsStatic,
  fetchurl,
  versionCheckHook,
  libpcap,
  pkg-config,
  openssl,
  lua5_4,
  pcre2,
  liblinear,
  libssh2,
  zlib,
  withLua ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nmap";
  version = "7.993";

  src = fetchurl {
    url = "https://nmap.org/dist/nmap-${finalAttrs.version}.tar.bz2";
    hash = "sha256-Jw5V8EkVv87LXbj+uVnUxbqGpIwJRSCk8cB1ceHHnFk=";
  };

  prePatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace libz/configure \
        --replace /usr/bin/libtool ar \
        --replace 'AR="libtool"' 'AR="ar"' \
        --replace 'ARFLAGS="-o"' 'ARFLAGS="-r"'
  '';

  configureFlags = [
    (if withLua then "--with-liblua=${lua5_4}" else "--without-liblua")
    "--without-ndiff"
    "--without-zenmap"
  ];

  postInstall = ''
    install -m 444 -D nselib/data/passwords.lst $out/share/wordlists/nmap.lst

    # ncat trusts the union of the OpenSSL default store and this vendored bundle.
    # Remove the bundle so that ncat uses only the system store.
    rm -r $out/share/ncat
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -change liblinear.so.5 ${liblinear.out}/lib/liblinear.5.dylib $out/bin/nmap
  '';

  makeFlags = lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    "AR=${stdenv.cc.bintools.targetPrefix}ar"
    "RANLIB=${stdenv.cc.bintools.targetPrefix}ranlib"
    "CC=${stdenv.cc.targetPrefix}gcc"
  ];

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    pcre2
    libssh2
    libpcap
    openssl
    zlib
  ]
  ++ lib.filter (lib.meta.availableOn stdenv.hostPlatform) [
    # If we omit liblinear, nmap will build it from vendored sources, which they patch for broader
    # platform support v.s. upstream liblinear (e.g. it supports static linking).
    liblinear
  ];

  enableParallelBuilding = true;

  doCheck = false; # fails 3 tests, probably needs the net

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = "-V";
  doInstallCheck = true;

  passthru.tests = {
    static = pkgsStatic.nmap;
  };

  meta = {
    description = "Free and open source utility for network discovery and security auditing";
    homepage = "http://www.nmap.org";
    changelog = "https://nmap.org/changelog.html#${finalAttrs.version}";
    license = lib.licenses.mkLicense {
      shortName = "NPSL";
      fullName = "Nmap Public Source License";
      free = false;
      redistributable = true;
      url = "https://svn.nmap.org/nmap/LICENSE";
    };
    platforms = lib.platforms.all;
    mainProgram = "nmap";
    maintainers = with lib.maintainers; [
      thoughtpolice
      fpletz
    ];
  };
})
