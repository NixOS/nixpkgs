{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:

let
  majorVersion = "1";
  minorVersion = "101";
in
stdenvNoCC.mkDerivation {
  pname = "f1_8";
  version = "${majorVersion}.${minorVersion}";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchzip {
    url = "https://note.com/api/v2/attachments/download/d83b2c4ec63d7826acaa76725d261ff4";
    hash = "sha256-pe1G8WeFAo+KYjjsNwn0JmtXFn9QugE1SeGwaqnl1F0=";
    stripRoot = false;
    extension = "zip";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    homepage = "https://dotcolon.net/font/f1_8/";
    description = "Weighted decorative font";
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ minijackson ];
    license = lib.licenses.ofl;
  };
}
