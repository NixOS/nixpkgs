{
  lib,
  stdenv,
  fetchFromGitHub,
  python3Packages,
  installFonts,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xits-math";
  version = "1.302";

  src = fetchFromGitHub {
    owner = "aliftype";
    repo = "xits";
    rev = "v${finalAttrs.version}";
    sha256 = "1x3r505dylz9rz8dj98h5n9d0zixyxmvvhnjnms9qxdrz9bxy9g1";
  };

  nativeBuildInputs =
    (with python3Packages; [
      python
      fonttools
      fontforge
    ])
    ++ [ installFonts ];

  postPatch = ''
    rm *.otf
  '';

  # installFonts adds a hook to `postInstall` that installs fonts
  # into the correct directories
  installPhase = ''
    runHook preInstall
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/aliftype/xits";
    description = "OpenType implementation of STIX fonts with math support";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.eclairevoyant ];
  };
})
