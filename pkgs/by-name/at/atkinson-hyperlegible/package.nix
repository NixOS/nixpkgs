{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  installFonts,
}:

stdenvNoCC.mkDerivation {
  pname = "atkinson-hyperlegible";
  version = "0-unstable-2021-04-29";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "googlefonts";
    repo = "atkinson-hyperlegible";
    rev = "1cb311624b2ddf88e9e37873999d165a8cd28b46";
    hash = "sha256-RN4m5gyY2OiPzRXgFVQ3pq6JdkPcMxV4fRlX2EK+gOM=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Typeface designed to offer greater legibility and readability for low vision readers";
    homepage = "https://brailleinstitute.org/freefont";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ zhaofengli ];
  };
}
