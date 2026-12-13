{
  lib,
  stdenv,
  pkg-config,
  autoreconfHook,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libspiro";
  version = "20261208";

  src = fetchFromGitHub {
    owner = "fontforge";
    repo = "libspiro";
    rev = finalAttrs.version;
    sha256 = "sha256-mIADVGy1abMDseHyWOj+xa+YvTVhzaPBFZTD/xloLME=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  meta = {
    description = "Library that simplifies the drawing of beautiful curves";
    homepage = "https://github.com/fontforge/libspiro";
    changelog = "https://github.com/fontforge/libspiro/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.erictapen ];
  };
})
