{
  lib,
  stdenv,
  libretls,
  nixosTests,
  openssl,
  fetchzip,
  pkg-config,
  libxcrypt,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pounce";
  version = "3.2";

  src = fetchzip {
    url = "https://git.causal.agency/pounce/snapshot/pounce-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-7FAB5kNOg465x8MFTyndJD4pqxJ6Wu3av+CbXGZuxWA=";
  };

  buildInputs = [
    libretls
    openssl
    libxcrypt
  ];

  nativeBuildInputs = [ pkg-config ];

  # instead of using pkg-config to discover openssl, we need to force it to use openssl.bin, and not openssl.lib
  postPatch = ''
    substituteInPlace configure \
      --replace-fail \
        "defvar OPENSSL_BIN openssl exec_prefix /bin/openssl" \
        "defstr OPENSSL_BIN ${lib.getExe openssl}"
  '';

  buildFlags = [ "all" ];

  makeFlags = [
    "PREFIX=$(out)"
  ];

  passthru.tests = {
    nixos = nixosTests.pounce;
  };

  meta = {
    homepage = "https://code.causal.agency/june/pounce";
    description = "Simple multi-client TLS-only IRC bouncer";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
    mainProgram = "pounce";
    maintainers = with lib.maintainers; [ edef ];
  };
})
