{
  lib,
  stdenv,
  fetchurl,
  gpgme,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nasty";
  version = "0.6";

  src = fetchurl {
    url = "https://www.vanheusden.com/nasty/nasty-${finalAttrs.version}.tgz";
    sha256 = "1dznlxr728k1pgy1kwmlm7ivyl3j3rlvkmq34qpwbwbj8rnja1vn";
  };

  buildInputs = [ gpgme ];

  installPhase = ''
    mkdir -p $out/bin
    cp nasty $out/bin
  '';

  meta = {
    description = "Recover the passphrase of your PGP or GPG-key";
    mainProgram = "nasty";
    longDescription = ''
      Nasty is a program that helps you to recover the passphrase of your PGP or GPG-key
      in case you forget or lost it. It is mostly a proof-of-concept: with a different implementation
      this program could be at least 100x faster.
    '';
    homepage = "http://www.vanheusden.com/nasty/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ davidak ];
    platforms = lib.platforms.unix;
  };
})
