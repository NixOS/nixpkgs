{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "anthy-unicode";
  version = "1.0.0.20260213";
  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "dev"
  ];

  meta = {
    description = "Hiragana text to Kana Kanji mixed text Japanese input method";
    homepage = "https://github.com/fujiwarat/anthy-unicode";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    platforms = lib.platforms.unix;
  };

  src = fetchFromGitHub {
    owner = "fujiwarat";
    repo = "anthy-unicode";
    rev = finalAttrs.version;
    hash = "sha256-lyd6cvuddQa535ZXhng6iQbP9cwfPXWXBEsqOEsjkHI=";
  };

  nativeBuildInputs = [
    autoreconfHook
  ];

  postPatch = ''
    substituteInPlace configure.ac \
      --replace-fail 'date +.%Y%m%d' 'echo .${lib.last (lib.splitVersion finalAttrs.version)}'
  '';
})
