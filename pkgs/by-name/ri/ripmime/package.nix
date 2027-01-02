{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ripmime";
  version = "1.4.1.1";
  src = fetchFromGitHub {
    owner = "inflex";
    repo = "ripMIME";
    tag = "${finalAttrs.version}";
    hash = "sha256-Sba5fdyzWXtN0zfQehVecE+rVrnId7EMDh1ujNn5wHM=";
  };

  preInstall = ''
    sed -i Makefile -e "s@LOCATION=.*@LOCATION=$out@" -e "s@man/man1@share/&@"
    mkdir -p "$out/bin" "$out/share/man/man1"
  '';

  env = {
    NIX_CFLAGS_COMPILE = " -Wno-error ";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    NIX_LDFLAGS = "-liconv";
  };

  meta = {
    description = "Attachment extractor for MIME messages";
    maintainers = with lib.maintainers; [ raskin ];
    homepage = "https://pldaniels.com/ripmime/";
    platforms = lib.platforms.all;
    mainProgram = "ripmime";
    license = lib.licenses.bsd3;
  };
})
