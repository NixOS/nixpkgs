{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  pam,
  openssl,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "duo-unix";
  version = "2.2.3";

  src = fetchurl {
    url = "https://dl.duosecurity.com/duo_unix-${finalAttrs.version}.tar.gz";
    hash = "sha256-t7MBY4P0Nz4m3FZv7LlOe4uX632bVGR9zKNyeQAYwD4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    bashNonInteractive # Shebang of duo_unix_support.sh
    pam
    openssl
    zlib
  ];
  configureFlags = [
    "--with-pam=$(out)/lib/security"
    "--prefix=$(out)"
    "--sysconfdir=$(out)/etc/duo"
    "--with-openssl=${openssl.dev}"
    "--enable-lib64=no"
  ];

  meta = {
    description = "Duo Security Unix login integration";
    homepage = "https://duosecurity.com";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.thoughtpolice ];
  };
})
